require "../diagnostics/collecting"

module Ctt::Transforming
  class Compiler
    include Diagnostics::Collecting

    @source : TreeRules
    @target : TreeRules
    @compiling : TreeRules
    @kind = Syntax::RulesKind::Source
    @rules = [] of Transforming::HistoryRule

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
      @emitter = Compiling::Emitter.new(@layers)
    end

    def compile : Transforming::Program
      source_declarations = compiled(@source)
      order_warnings = Layers::OrderWarnings.new(source_declarations, @source.selectors).warnings
      attach_sources
      target_declarations = compiled(@target)
      order_warnings += Layers::OrderWarnings.new(target_declarations, @target.selectors, custom_only: true).warnings
      warnings = @bundle.warnings + @layers.warnings + @source.selectors.warnings + order_warnings +
                 @target.selectors.warnings

      Transforming::Program.new(
        source_declarations, @rules, warnings, @config, target_declarations, @source.error_rules, @target.error_rules,
        @bundle.sheets_read,
      )
    end

    def exports : Array(Exports::Export)
      @bundle.exports.compact_map { |export| exported(export) }
    end

    private def exported(export : Syntax::Export) : Exports::Export?
      path = out_path(export.path) || return nil

      Exports::PathExport.new(Trees::TreeName.of(export.tree), path)
    end

    private def exported(export : Syntax::ExportRules) : Exports::Export?
      target = export.tree.target?
      @compiling, @kind = target ? {@target, Syntax::RulesKind::Target} : {@source, Syntax::RulesKind::Source}
      block = @compiling.resolved([Syntax::Rules.new(@kind, export.position, nil, export.rules)]).first
      rules = block.rules.compact_map { |rule| Diagnostics::Collecting.collect(@errors) { export_rule(rule) } }

      Exports::RulesExport.new(Trees::TreeName.of(export.tree), rules)
    end

    private def exported(export : Syntax::ExportSchema) : Exports::Export?
      given = export.path.try { |path| [path] }
      given ||= export.options.compact_map { |option| Diagnostics::Collecting.collect(@errors) { schema_path(option) } }
      path = given.compact_map { |held| out_path(held) }.last? || return nil

      Exports::SchemaExport.new(Trees::TreeName.of(export.tree), path)
    end

    private def schema_path(option : Syntax::Declaration) : Syntax::SettingValue
      raise Exports::UnknownOptionError.new(option.position, option.property) unless option.property == Exports::FILE

      value = option.value
      unless option.values.size == 1 && value.kind.text?
        found = "'#{option.values.join(", ")}'"
        raise Parsing::ExpectedError.new(value.position, Parsing::TokenNonterminals::PATH, found)
      end

      Syntax::SettingValue.new(value.text, value.position, literal: true)
    end

    private def out_path(path : Syntax::SettingValue) : Syntax::SettingValue?
      problem = Parsing::OutPath.problem(path.text, path.position) || return path
      @errors << problem

      nil
    end

    private def export_rule(rule : Syntax::Rule) : Exports::ExportRule?
      @compiling.selectors.allowed = rule.allowed
      @compiling.reads.allowed = rule.allowed
      @compiling.selectors.check_selectors(rule)
      files = rule.declarations.select do |syntax|
        Diagnostics::Collecting.collect(@errors) { export_option(rule, syntax) }
      end

      files.last?.try { |file| Exports::ExportRule.new(rule, Declarations::Value.of(file.value)) }
    end

    private def export_option(rule : Syntax::Rule, syntax : Syntax::Declaration) : Bool
      raise Exports::UnknownOptionError.new(syntax.position, syntax.property) unless syntax.property == Exports::FILE

      Attributes::CustomAttributeChecker.new(rule, syntax, @compiling.selectors, @compiling.reads).check

      true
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
      blocks = [] of Int32
      tree_rules.blocks.each_with_index do |rules, block|
        before = @emitter.size
        checking { collect(rules) }
        (@emitter.size - before).times { blocks << block }
      end

      written(@emitter.take, blocks).sort_by! { |compiled| {compiled.key, compiled.sequence} }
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
      return true if rule.place.try(&.entries) || Layers::OrderWarnings.reads?(rule)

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

      order = rule.orders.reduce(base) { |outer, spec| @layers.resolve(outer, spec) }
      @compiling.error_rules << rule if rule.error
      rule.place.try { |place| @compiling.selectors.check_kept(rule, place) }
      opening = rule.declarations.first?.try { |syntax| declared(rule, syntax, order) }
      orders = [] of String
      rule.declarations.each_with_index do |syntax, at|
        checking do
          declared = at.zero? && opening ? opening : declared(rule, syntax, order)
          orders << @emitter.order(declared)
          declared.form.compile(declared, @emitter)
          valued(declared).try { |values| values.form.compile(values, @emitter) }
        end
      end
      @rules << Transforming::HistoryRule.new(rule, orders, changing?(rule), @kind)
    end

    private def valued(declared : Compiling::Declared) : Compiling::Declared?
      return unless declared.form.is_a?(Compiling::ChildForm)
      return unless declared.types.includes?(Attributes::AttributeType::DataType)
      return unless declared.types.includes?(Attributes::AttributeType::NodeType)
      return unless declared.syntax.values.all?(&.kind.name?)

      types = Set{Attributes::AttributeType::DataType}
      declared.copy_with(types: types, held: nil, form: Compiling::ValueForm.new)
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
    ) : Compiling::Declared
      custom = syntax.property.naming.custom?
      types = custom ? Set(Attributes::AttributeType).new : attribute_types(rule, syntax)
      selectors, reads = @compiling.selectors, @compiling.reads
      held = Extensions::ChildNodeChecker.new(rule, syntax, selectors, reads).held unless custom
      union = Attributes::UnionChecker.new(rule, syntax, selectors, reads)
      form = form_of(rule, syntax, types, held, union)

      Compiling::Declared.new(rule, syntax, order, types, held, @compiling, union, form)
    end

    private def form_of(
      rule : Syntax::Rule,
      syntax : Syntax::Declaration,
      types : Set(Attributes::AttributeType),
      held : {Array(Schemas::NodeType), Attributes::CollectionShape?}?,
      union : Attributes::UnionChecker,
    ) : Compiling::Form
      return Compiling::CustomForm.new(@kind.map?) if syntax.property.naming.custom?
      return Compiling::MapForm.new if @kind.map?
      return Compiling::SplitForm.new if union.split?

      held.try { |children, _| return Compiling::ChildForm.new(children) }
      return Compiling::RefForm.new if types.includes?(Attributes::AttributeType::Ref) && syntax.value.kind.call?
      return Compiling::EntryForm.new if syntax.place.try(&.entries)

      Compiling::ValueForm.new
    end

    private def attribute_types(rule : Syntax::Rule, syntax : Syntax::Declaration) : Set(Attributes::AttributeType)
      found = Set(Attributes::AttributeType).new
      @compiling.selectors.given_on(rule) do |node_type|
        node_type.attribute_named(syntax.property, syntax.exact).try { |attribute| found << attribute.attribute_type }

        nil
      end

      found
    end

    private def placed(rule : Syntax::Rule) : Array(Syntax::Rule)
      return [rule] if rule.declarations.empty? && !rule.error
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

        rule.copy_with(selectors: owners, declarations: declarations, boxed_place: Box.new(place))
      end

      nodes.empty? ? placed : placed + [rule.copy_with(selectors: nodes)]
    end
  end
end
