require "../diagnostics/collecting"

module Ctt::Transforming
  class Compiler
    include Diagnostics::Collecting

    @steps = [] of Declarations::Step
    @rules = [] of Transforming::HistoryRule

    def initialize(
      @bundle : Sheets::Bundle,
      @schema : Schemas::Schema?,
      @layers : Layers::Matrix,
      @config : Hash(String, Syntax::CustomAttribute) = {} of String => Syntax::CustomAttribute,
    )
      @selectors = Selectors::SelectorChecker.new(@schema)
      properties = @bundle.rules.flat_map(&.rules).flat_map(&.declarations).map(&.property)
      ruled = properties.select { |name| name.naming.custom? }
      @selectors.customs = Config::CustomAttributes.new(ruled.to_set + @config.keys.to_set, ruled.to_set, @config)
    end

    def compile : Transforming::Program
      blocks = [] of Int32
      @bundle.rules.each_with_index do |rules, block|
        before = @steps.size
        checking { collect(rules) }
        (@steps.size - before).times { blocks << block }
      end
      @steps = written(@steps, blocks).sort_by! { |step| {step.key, step.sequence} }

      warnings = @bundle.warnings + @layers.warnings + @selectors.warnings +
                 Layers::OrderWarnings.new(@steps, @selectors).warnings

      Transforming::Program.new(@steps, @rules, warnings, @config)
    end

    private def written(steps : Array(Declarations::Step), blocks : Array(Int32)) : Array(Declarations::Step)
      by_place = steps.each_with_index.to_a.sort_by do |step, index|
        at = step.declaration.position
        {blocks[index], at.line, at.column, index}
      end

      by_place.map_with_index { |(step, _), sequence| step.with_sequence(sequence) }
    end

    private def changing?(rule : Syntax::Rule) : Bool
      return true unless Layers::OrderWarnings.attribute_reads(rule).empty?

      rule.selectors.any? do |selector|
        selector.compounds.any? { |compound| compound.simple_selectors.any?(&.is_a?(Selectors::AttributeNodeSelector)) }
      end
    end

    private def collect(rules : Syntax::Rules) : Nil
      base = @layers.resolve(Layers::Matrix::BUILT_IN, rules.order)
      rules.rules.each do |written|
        placed(written).each { |rule| checking { compile_rule(rule, base) } }
      end
    end

    private def compile_rule(rule : Syntax::Rule, base : Layers::ResolvedOrder) : Nil
      @selectors.check(rule)
      order = rule.orders.reduce(base) { |outer, spec| @layers.resolve(outer, spec) }
      opening = rule.declarations.first?.try { |declaration| declared(rule, declaration, order) }
      first = @layers.name(order, opening.try(&.phase) || Layers::Phase::Build)
      @rules << Transforming::HistoryRule.new(rule, first, changing?(rule))
      rule.declarations.each_with_index do |declaration, at|
        checking { compile_declaration(at.zero? && opening ? opening : declared(rule, declaration, order)) }
      end
    end

    private def declared(
      rule : Syntax::Rule,
      declaration : Syntax::Declaration,
      order : Layers::ResolvedOrder,
    ) : Declared
      custom = declaration.property.naming.custom?
      types = custom ? Set(Attributes::AttributeType).new : attribute_types(rule, declaration)
      held = Extensions::ChildNodeChecker.new(rule, declaration, @selectors).held unless custom

      Declared.new(rule, declaration, order, types, held, phase(custom, types, held))
    end

    private def compile_declaration(declared : Declared) : Nil
      rule, declaration = declared.rule, declared.declaration
      return custom_step(declared) if declaration.property.naming.custom?

      declared.held.try { |child, list| return child_step(declared, child, list) }

      checker = Attributes::ValueChecker.new(rule, declaration, @selectors)
      auto = checker.value.checked_auto?
      checker.check
      computed = auto || checker.computed?
      given = written_json(declaration) unless computed

      add_step(declared, attribute_type(declared.types), given, auto)
    end

    private def attribute_type(types : Set(Attributes::AttributeType)) : Attributes::AttributeType
      return Attributes::AttributeType::Ref if types.includes?(Attributes::AttributeType::Ref)
      return Attributes::AttributeType::Mark if types.includes?(Attributes::AttributeType::Mark)

      Attributes::AttributeType::DataType
    end

    private def custom_step(declared : Declared) : Nil
      Config::CustomAttributeChecker.new(declared.rule, declared.declaration, @selectors).check
      add_step(declared, nil, nil, false)
    end

    private def child_step(declared : Declared, child : Schemas::NodeType, list : Bool) : Nil
      declaration = declared.declaration
      Extensions::ChildNodeChecker.new(declared.rule, declaration, @selectors).check(child, list)
      value = declaration.value
      cleared = JSON::Any.new(nil) if value.kind.null?
      add_step(declared, Attributes::AttributeType::NodeType, cleared, value.auto?)
    end

    private def attribute_types(rule : Syntax::Rule, declaration : Syntax::Declaration) : Set(Attributes::AttributeType)
      found = Set(Attributes::AttributeType).new
      @selectors.given_on(rule) do |node_type|
        node_type.attribute_named(declaration.property).try { |attribute| found << attribute.attribute_type }

        nil
      end

      found
    end

    private record Declared,
      rule : Syntax::Rule,
      declaration : Syntax::Declaration,
      outer : Layers::ResolvedOrder,
      types : Set(Attributes::AttributeType),
      held : {Schemas::NodeType, Bool}?,
      phase : Layers::Phase

    private def add_step(
      declared : Declared,
      attribute_type : Attributes::AttributeType?,
      value : JSON::Any?,
      auto : Bool,
    ) : Nil
      declaration = declared.declaration
      phase = declared.phase
      order = @layers.resolve(declared.outer, declaration.order)
      name = declaration.property
      fields = {
        rule:           declared.rule,
        declaration:    declaration,
        attribute_type: attribute_type,
        phase:          phase,
        name:           name,
        name_id:        name.naming.id,
        value:          value,
        key:            @layers.value(order, phase),
        order:          @layers.name(order, phase),
        tier:           order.global ? nil : order.tier,
        sequence:       @steps.size,
        auto:           auto,
      }
      @steps << step(attribute_type, declaration, fields)
    end

    private def step(type : Attributes::AttributeType?, declaration : Syntax::Declaration, fields) : Declarations::Step
      return Config::CustomAttributeStep.new(**fields) if type.nil?
      return Extensions::ChildNodeStep.new(**fields) if type.node_type?
      return CrossLinks::RefStep.new(**fields) if type.ref? && declaration.value.kind.call?
      return Collections::EntryStep.new(**fields) if declaration.place.try(&.entries)

      Attributes::ValueStep.new(**fields)
    end

    private def phase(
      custom : Bool,
      types : Set(Attributes::AttributeType),
      held : {Schemas::NodeType, Bool}?,
    ) : Layers::Phase
      return Layers::Phase::Custom if custom

      built = held || types.any? { |type| type.mark? || type.ref? }

      built ? Layers::Phase::Build : Layers::Phase::Configure
    end

    private def written_json(declaration : Syntax::Declaration) : JSON::Any
      value = declaration.value

      Syntax::Value.json(value.kind.call? ? value.args : declaration.values)
    end

    private def placed(rule : Syntax::Rule) : Array(Syntax::Rule)
      return [rule] if rule.declarations.empty?
      return [rule] unless rule.declarations.all? { |declaration| declaration.property == Syntax::Declaration::CONTENT }

      pairs = [] of {Syntax::Selector, Syntax::ContentPlace}
      nodes = [] of Syntax::Selector
      rule.selectors.each do |selector|
        ending = Functions::Ending.new(selector)
        places = ending.places(@selectors)
        places.each { |place| pairs << {selector, place} }
        nodes << selector if places.empty? || ending.loose_key? || ending.loose_every?
      end
      return [rule] if pairs.empty?

      placed = pairs.group_by(&.[1]).map do |place, grouped|
        owners = grouped.map { |selector, _| Functions::Ending.new(selector).placed_owner(place) }
        declarations = rule.declarations.map do |declaration|
          declaration.copy_with(property: place.attribute, place: place)
        end

        rule.copy_with(selectors: owners, declarations: declarations)
      end

      nodes.empty? ? placed : placed + [rule.copy_with(selectors: nodes)]
    end
  end
end
