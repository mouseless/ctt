require "../diagnostics/collecting"

module Ctt::Transforming
  class Compiler
    include Diagnostics::Collecting

    private record Declared,
      rule : Syntax::Rule,
      syntax : Syntax::Declaration,
      outer : Layers::ResolvedOrder,
      types : Set(Attributes::AttributeType),
      held : {Array(Schemas::NodeType), Bool}?,
      phase : Layers::Phase?,
      split : Bool

    @source : TreeRules
    @target : TreeRules
    @compiling : TreeRules
    @kind = Syntax::RulesKind::Source
    @compiled = [] of Declarations::Declaration
    @rules = [] of Transforming::HistoryRule
    @slots = 0

    def initialize(
      @bundle : Sheets::Bundle,
      source_schema : Schemas::Schema,
      target_schema : Schemas::Schema,
      @layers : Layers::Matrix,
      @config : Hash(String, Syntax::CustomAttribute) = {} of String => Syntax::CustomAttribute,
    )
      source_blocks = @bundle.rules.select(&.kind.source?)
      properties = @bundle.rules.flat_map(&.rules).flat_map(&.declarations).map(&.property)
      ruled = properties.select { |name| name.naming.custom? }
      source_ruled = source_blocks.flat_map(&.rules).flat_map(&.declarations).map(&.property).select(&.naming.custom?)
      custom_attributes = Attributes::CustomAttributes.new(
        ruled.to_set + @config.keys.to_set, ruled.to_set, @config, source_ruled.to_set + @config.keys.to_set,
      )
      @source = TreeRules.new(source_blocks, source_schema, custom_attributes)
      @target = TreeRules.new(@bundle.rules.reject(&.kind.source?), target_schema, custom_attributes, @source.selectors)
      @compiling = @source
    end

    def compile : Transforming::Program
      source_declarations = compiled(@source)
      order_warnings = Layers::OrderWarnings.new(source_declarations, @source.selectors).warnings
      attach_sources
      target_declarations = compiled(@target)
      order_warnings += Layers::OrderWarnings.new(target_declarations, @target.selectors, custom_only: true).warnings
      warnings = @bundle.warnings + @layers.warnings + @source.selectors.warnings + order_warnings +
                 @target.selectors.warnings

      Transforming::Program.new(source_declarations, @rules, warnings, @config, target_declarations)
    end

    private def attach_sources : Nil
      read = Functions::Checking.new(nil, @source.selectors)
      @target.blocks.select(&.kind.map?).flat_map(&.rules).each do |rule|
        rule.declarations.each do |syntax|
          value = Declarations::Value.of(syntax.value)
          next unless value.reading.is_a?(Functions::Select)

          given = Diagnostics::Collecting.collect([] of Error) { value.given(read) }
          if value.selectors.all? { |found| Functions::Ending.new(found).values_hash_ending?(read.selectors) }
            given = given.try(&.copy_with(shape: Functions::GivenShape::Hash))
          end
          rule.selectors.each { |selector| attach_source(selector, syntax, given) }
        end
      end
    end

    private def attach_source(
      selector : Syntax::Selector,
      syntax : Syntax::Declaration,
      given : Functions::Given?,
    ) : Nil
      owner = @target.selectors.named_type_of(selector) || return
      attribute = owner.attribute_named(syntax.property) || return

      @target.selectors.attached_sources.attach(owner, attribute, given, @target.selectors.schema)
    end

    private def compiled(tree_rules : TreeRules) : Array(Declarations::Declaration)
      @compiling = tree_rules
      @compiled = [] of Declarations::Declaration
      blocks = [] of Int32
      tree_rules.blocks.each_with_index do |rules, block|
        before = @compiled.size
        checking { collect(rules) }
        (@compiled.size - before).times { blocks << block }
      end

      written(@compiled, blocks).sort_by! { |compiled| {compiled.key, compiled.sequence} }
    end

    private def written(
      compiled : Array(Declarations::Declaration),
      blocks : Array(Int32),
    ) : Array(Declarations::Declaration)
      by_place = compiled.each_with_index.to_a.sort_by do |compiled, index|
        at = compiled.syntax.position
        {blocks[index], at.line, at.column, index}
      end

      by_place.map_with_index { |(compiled, _), sequence| compiled.with_sequence(sequence) }
    end

    private def changing?(rule : Syntax::Rule) : Bool
      return true if Layers::OrderWarnings.reads?(rule)

      rule.selectors.any? do |selector|
        selector.compounds.any? { |compound| compound.simple_selectors.any?(&.is_a?(Selectors::AttributeNodeSelector)) }
      end
    end

    private def collect(rules : Syntax::Rules) : Nil
      @kind = rules.kind
      base = @layers.resolve(Layers::Matrix::BUILT_IN, rules.order)
      rules.rules.each do |written|
        placed(written).each { |rule| checking { compile_rule(rule, base) } }
      end
    end

    private def compile_rule(rule : Syntax::Rule, base : Layers::ResolvedOrder) : Nil
      @compiling.selectors.allowed = rule.allowed
      @compiling.reads.allowed = rule.allowed
      return unless selectors_fit?(rule)

      rule = rule.copy_with(declarations: rule.declarations.map { |syntax| entry_of(rule, syntax) })

      rule.declarations.first?.try(&.place).try { |place| @compiling.selectors.check_kept(rule, place) }
      order = rule.orders.reduce(base) { |outer, spec| @layers.resolve(outer, spec) }
      opening = rule.declarations.first?.try { |syntax| declared(rule, syntax, order) }
      first = @layers.name(order, opening ? opening.phase : Layers::Phase::Build)
      @rules << Transforming::HistoryRule.new(rule, first, changing?(rule), @kind)
      rule.declarations.each_with_index do |syntax, at|
        checking { compile_declaration(at.zero? && opening ? opening : declared(rule, syntax, order)) }
      end
    end

    private def entry_of(rule : Syntax::Rule, syntax : Syntax::Declaration) : Syntax::Declaration
      bare = syntax.value
      name = bare.args.first? if syntax.values.size == 1 && bare.kind.text? && bare.args.size == 1
      return syntax unless name && name.kind.name?
      return syntax unless attribute_types(rule, syntax) == Set{Attributes::AttributeType::DataType}

      key = bare.copy_with(args: [] of Syntax::Value, default: nil)
      entry = Syntax::Value.new(Syntax::ValueKind::Entry, bare.text, bare.position, [key, name])

      syntax.copy_with(values: [entry], default: bare.default)
    end

    private def selectors_fit?(rule : Syntax::Rule) : Bool
      @compiling.selectors.check(rule)

      true
    rescue error : Attributes::UnknownAttributeError
      raise error unless rule.block

      false
    end

    private def declared(
      rule : Syntax::Rule,
      syntax : Syntax::Declaration,
      order : Layers::ResolvedOrder,
    ) : Declared
      custom = syntax.property.naming.custom?
      types = custom ? Set(Attributes::AttributeType).new : attribute_types(rule, syntax)
      checker = Extensions::ChildNodeChecker.new(rule, syntax, @compiling.selectors, @compiling.reads) unless custom
      held = checker.try(&.held)
      split = !@kind.map? && checker.try(&.value_given?) == true
      return Declared.new(rule, syntax, order, types, nil, Layers::Phase::Build, true) if split

      Declared.new(rule, syntax, order, types, held, phase(custom, types, held), false)
    end

    private def compile_declaration(declared : Declared) : Nil
      rule, syntax = declared.rule, declared.syntax
      if syntax.property.naming.custom?
        raise Rules::ValueInMapError.literal(syntax.value.position, syntax.value.to_s) if @kind.map?

        return custom_declaration(declared)
      end

      refuse_unknown_name(declared)
      return map_declaration(declared) if @kind.map?

      declared.held.try { |children, _| return child_declaration(declared, children) }

      checker = Attributes::ValueChecker.new(rule, syntax, @compiling.selectors, @compiling.reads)
      auto = checker.value.auto?
      checker.check
      computed = auto || checker.computed?
      given = written_value(syntax) unless computed
      return split_declaration(declared, given, auto) if declared.split

      add_declaration(declared, attribute_type(declared.types), given, auto)
    end

    private def entry_declaration(declared : Declared) : Nil
      checker = Attributes::ValueChecker.new(declared.rule, declared.syntax, @compiling.selectors, @compiling.reads)
      checker.check

      add_declaration(declared, Attributes::AttributeType::DataType, nil, checker.value.auto?)
    end

    private def split_declaration(declared : Declared, given : Trees::Value?, auto : Bool) : Nil
      slot = @slots += 1
      built = fields_of(declared, Attributes::AttributeType::DataType, nil, auto, declared.phase, slot)
      @compiled << Extensions::ValueSlotDeclaration.new(**built)
      add_declaration(declared, attribute_type(declared.types), given, auto, value_phase(declared), slot)
    end

    private def attribute_type(types : Set(Attributes::AttributeType)) : Attributes::AttributeType
      return Attributes::AttributeType::Ref if types.includes?(Attributes::AttributeType::Ref)
      return Attributes::AttributeType::Mark if types.includes?(Attributes::AttributeType::Mark)

      Attributes::AttributeType::DataType
    end

    private def custom_declaration(declared : Declared) : Nil
      selectors, reads = @compiling.selectors, @compiling.reads
      Attributes::CustomAttributeChecker.new(declared.rule, declared.syntax, selectors, reads).check
      add_declaration(declared, nil, nil, false)
    end

    private def map_declaration(declared : Declared) : Nil
      checker = Rules::MapChecker.new(declared.rule, declared.syntax, @compiling.selectors, @compiling.reads)
      checker.check
      add_declaration(declared, Attributes::AttributeType::NodeType, nil, false)
      return unless declared.held.try(&.[1])
      return add_implied(declared, nil, true) unless checker.keyword?

      value = declared.syntax.value
      cleared = Trees::NONE if value.kind.none?
      add_implied(declared, cleared, value.auto?)
    end

    private def add_implied(declared : Declared, value : Trees::Value?, auto : Bool) : Nil
      fields = fields_of(declared, Attributes::AttributeType::NodeType, value, auto, declared.phase)
      @compiled << Extensions::ChildNodeDeclaration.new(**fields)
    end

    private def child_declaration(declared : Declared, children : Array(Schemas::NodeType)) : Nil
      rule, syntax = declared.rule, declared.syntax
      selectors, reads = @compiling.selectors, @compiling.reads
      given, built = Extensions::ChildNodeChecker.new(rule, syntax, selectors, reads).items
      return entry_declaration(declared) if built.empty? && syntax.place.try(&.entries)
      unless built.empty?
        Extensions::ChildNodeChecker.new(rule, syntax.copy_with(values: built), selectors, reads).check(children)
      end
      value = syntax.value
      cleared = Trees::NONE if value.kind.none?
      slot = @slots += 1 unless given.empty?
      phase = configures?(declared) ? Layers::Phase::Configure : declared.phase
      add_declaration(declared, Attributes::AttributeType::NodeType, cleared, value.auto?, phase, slot)
      slot.try { |held| placed_values(declared.copy_with(syntax: syntax.copy_with(values: given)), held) }
    end

    private def value_phase(declared : Declared) : Layers::Phase
      checker = Extensions::ChildNodeChecker.new(declared.rule, declared.syntax, @compiling.selectors, @compiling.reads)

      checker.marks_take? ? Layers::Phase::Build : Layers::Phase::Configure
    end

    private def configures?(declared : Declared) : Bool
      checker = Extensions::ChildNodeChecker.new(declared.rule, declared.syntax, @compiling.selectors, @compiling.reads)

      checker.configures?
    end

    private def placed_values(declared : Declared, slot : Int32) : Nil
      Attributes::ValueChecker.new(declared.rule, declared.syntax, @compiling.selectors, @compiling.reads).check
      fields = fields_of(declared, Attributes::AttributeType::DataType, nil, false, value_phase(declared), slot)
      @compiled << Extensions::PlacedValuesDeclaration.new(**fields)
    end

    private def refuse_unknown_name(declared : Declared) : Nil
      rule, syntax = declared.rule, declared.syntax
      return unless declared.types.empty? && syntax.place.nil? && rule.allows?(Attributes::UnknownAttributeError::CODE)

      selectors = @compiling.selectors
      return unless rule.selectors.all? { |selector| selectors.named_type_of(selector).nil? }

      names = selectors.schema.attribute_names
      return if names.any?(&.naming.same?(syntax.property))

      raise Selectors::AnyNodeTypeAttributeError.new(syntax.position, syntax.property, names)
    end

    private def attribute_types(rule : Syntax::Rule, syntax : Syntax::Declaration) : Set(Attributes::AttributeType)
      found = Set(Attributes::AttributeType).new
      @compiling.selectors.given_on(rule) do |node_type|
        node_type.attribute_named(syntax.property, syntax.exact).try { |attribute| found << attribute.attribute_type }

        nil
      end

      found
    end

    private def add_declaration(
      declared : Declared,
      attribute_type : Attributes::AttributeType?,
      value : Trees::Value?,
      auto : Bool,
      phase : Layers::Phase? = declared.phase,
      slot : Int32? = nil,
    ) : Nil
      fields = fields_of(declared, attribute_type, value, auto, phase, slot)
      @compiled << declaration_of(attribute_type, declared.syntax, fields)
    end

    private def fields_of(
      declared : Declared,
      attribute_type : Attributes::AttributeType?,
      value : Trees::Value?,
      auto : Bool,
      phase : Layers::Phase?,
      slot : Int32? = nil,
    )
      syntax = declared.syntax
      order = @layers.resolve(declared.outer, syntax.order)
      name = syntax.property

      {
        rule:           declared.rule,
        syntax:         syntax,
        attribute_type: attribute_type,
        phase:          phase,
        name:           name,
        name_id:        name.naming.id,
        value:          value,
        key:            @layers.value(order, phase),
        order:          @layers.name(order, phase),
        tier:           order.global ? nil : order.tier,
        sequence:       @compiled.size,
        auto:           auto,
        slot:           slot,
      }
    end

    private def declaration_of(
      type : Attributes::AttributeType?,
      syntax : Syntax::Declaration,
      fields,
    ) : Declarations::Declaration
      return Attributes::CustomAttributeDeclaration.new(**fields) if type.nil?
      return Rules::MapDeclaration.new(**fields) if @kind.map?
      return Extensions::ChildNodeDeclaration.new(**fields) if type.node_type?
      return CrossLinks::RefDeclaration.new(**fields) if type.ref? && syntax.value.kind.call?
      return Collections::EntryDeclaration.new(**fields) if syntax.place.try(&.entries)

      Attributes::ValueDeclaration.new(**fields)
    end

    private def phase(
      custom : Bool,
      types : Set(Attributes::AttributeType),
      held : {Array(Schemas::NodeType), Bool}?,
    ) : Layers::Phase?
      return nil if custom

      built = @kind.map? || held || types.any? { |type| type.mark? || type.ref? }

      built ? Layers::Phase::Build : Layers::Phase::Configure
    end

    private def written_value(syntax : Syntax::Declaration) : Trees::Value
      value = syntax.value

      Syntax::Value.combined(value.kind.call? ? value.args : syntax.values)
    end

    private def placed(rule : Syntax::Rule) : Array(Syntax::Rule)
      return [rule] if rule.declarations.empty?
      return [rule] unless rule.declarations.all? { |syntax| syntax.property == Syntax::Declaration::CONTENT }

      pairs = [] of {Syntax::Selector, Syntax::ContentPlace}
      nodes = [] of Syntax::Selector
      rule.selectors.each do |selector|
        ending = Functions::Ending.new(selector)
        places = ending.places(@compiling.selectors)
        places.each { |place| pairs << {selector, place} }
        nodes << selector if places.empty? || ending.loose_key? || ending.loose_every?
      end
      return [rule] if pairs.empty?

      placed = pairs.group_by(&.[1]).map do |place, grouped|
        owners = grouped.map { |selector, _| Functions::Ending.new(selector).placed_owner(place) }
        declarations = rule.declarations.map do |syntax|
          syntax.copy_with(property: place.attribute, place: place)
        end

        rule.copy_with(selectors: owners, declarations: declarations)
      end

      nodes.empty? ? placed : placed + [rule.copy_with(selectors: nodes)]
    end
  end
end
