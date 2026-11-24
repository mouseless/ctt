require "../diagnostics/collecting"

module Ctt::Transforming
  class Compiler
    include Diagnostics::Collecting

    @steps = [] of Step
    @rules = [] of TracedRule

    def initialize(
      @bundle : Loading::Bundle,
      @schema : Domain::Schema?,
      @layers : Layers,
      @config : Hash(String, Syntax::CustomSetting) = {} of String => Syntax::CustomSetting,
    )
      @selectors = SelectorChecker.new(@schema)
      ruled = @bundle.targets.flat_map(&.rules).flat_map(&.declarations).map(&.property).select(&.starts_with?(CUSTOM))
      @selectors.customs = Functions::Customs.new(ruled.to_set + @config.keys.to_set, ruled.to_set, @config)
    end

    CUSTOM = "--"

    def compile : Program
      blocks = [] of Int32
      @bundle.targets.each_with_index do |target, block|
        before = @steps.size
        checking { collect(target) }
        (@steps.size - before).times { blocks << block }
      end
      @steps = written(@steps, blocks).sort_by! { |step| {step.key, step.sequence} }

      warnings = @bundle.warnings + @layers.warnings + @selectors.warnings + OrderWarnings.new(@steps).warnings

      Program.new(@steps, @rules, warnings, @config)
    end

    private def written(steps : Array(Step), blocks : Array(Int32)) : Array(Step)
      by_place = steps.each_with_index.to_a.sort_by do |step, index|
        at = step.declaration.position
        {blocks[index], at.line, at.column, index}
      end

      by_place.map_with_index { |(step, _), sequence| step.copy_with(sequence: sequence) }
    end

    private def changing?(rule : Syntax::Rule) : Bool
      return true unless OrderWarnings.attribute_reads(rule).empty?

      rule.selectors.any? do |selector|
        selector.compounds.any? { |compound| compound.simple_selectors.any?(&.is_a?(Selectors::AttributeNodeSelector)) }
      end
    end

    private def collect(target : Syntax::Target) : Nil
      base = @layers.resolve(Layers::BUILT_IN, target.order)
      target.rules.each do |written|
        Places.rewrite(written).each { |rule| checking { compile_rule(rule, base) } }
      end
    end

    private def compile_rule(rule : Syntax::Rule, base : ResolvedOrder) : Nil
      @selectors.check(rule)
      order = rule.orders.reduce(base) { |outer, spec| @layers.resolve(outer, spec) }
      first = @layers.name(order, phase(rule, rule.declarations.first?))
      @rules << TracedRule.new(rule, first, changing?(rule))
      rule.declarations.each { |declaration| checking { field(Declared.new(rule, declaration, order)) } }
    end

    private def field(declared : Declared) : Nil
      rule, declaration = declared.rule, declared.declaration
      return custom_step(declared) if declaration.property.starts_with?(CUSTOM)

      held = ChildNodes.held(@schema, @selectors, rule, declaration)
      held.try { |child, list| return child_step(declared, child, list) }

      auto = check_declaration(rule, declaration)
      given = ValueChecker.given(declaration) unless auto || ValueChecker.computed?(declaration)

      add_step(declared, action(rule, declaration), phase(rule, declaration), given, auto)
    end

    private def check_declaration(rule : Syntax::Rule, declaration : Syntax::Declaration) : Bool
      value = declaration.value
      block_on_data(rule, declaration) if value.kind.block?

      auto = ValueChecker.auto?(value)
      ValueChecker.check_names(declaration)
      edited = @schema.try(&.id?(declaration.property)) || false
      rule.selectors.each do |selector|
        node_type = @selectors.named_type_of(selector)
        raise IdEditedError.new(declaration.position, declaration.property) if edited && node_type.nil?

        node_types_given(node_type, declaration).each do |given, field|
          check_field(given, field, declaration, node_type && given)
        end
      end

      auto
    end

    private def action(rule : Syntax::Rule, declaration : Syntax::Declaration) : Action
      value = declaration.value
      if value.kind.call?
        return Action::Ref if referenced(rule, declaration)
        return Action::Function unless Functions.reading?(value)
      end

      marked(rule, declaration) ? Action::Mark : Action::Field
    end

    private def block_on_data(rule : Syntax::Rule, declaration : Syntax::Declaration) : NoReturn
      value = declaration.value
      types = @selectors.given_on(rule) { |given| data_types(given, declaration.property) }
      raise Diagnostics::NotSupportedError.new(value.position, value.text) unless types

      raise TypeMismatchError.new(value.position, declaration.property, types, "a node")
    end

    private def data_types(node_type : Domain::NodeType, name : String) : Array(String)?
      field = node_type.field(name) || return nil
      return nil if node_type.references.has_key?(field)

      node_type.types[field]?
    end

    private def node_types_given(
      node_type : Domain::NodeType?,
      declaration : Syntax::Declaration,
    ) : Array({Domain::NodeType, String})
      unless node_type
        node_types = @schema.try(&.node_types.values) || [] of Domain::NodeType

        return node_types.compact_map { |any| any.field(declaration.property).try { |field| {any, field} } }
      end

      field = node_type.field(declaration.property) || raise UnknownAttributeError.new(
        declaration.position,
        node_type.keyword,
        declaration.property,
        node_type.attribute_names,
      )

      [{node_type, field}]
    end

    private def check_field(
      node_type : Domain::NodeType,
      field : String,
      declaration : Syntax::Declaration,
      named : Domain::NodeType?,
    ) : Nil
      value = declaration.value
      raise IdEditedError.new(declaration.position, declaration.property) if @schema.try(&.id?(declaration.property))

      auto = ValueChecker.auto?(value)
      return Refs.check(node_type, field, declaration, auto, @selectors) if node_type.references.has_key?(field)

      checking = Functions::Checking.new(named, @selectors, declaration.place)
      if Functions.reading?(value)
        Functions.check(value, checking)
        ValueChecker.check_call(declaration, value, node_type, field, @selectors)
      elsif value.kind.call?
        function = Functions.checked_list(value) || Functions.unbuilt(value)
        function.check(declaration, node_type.items[field]?, checking)
      end

      if node_type.hash?(field)
        items = node_type.items[field]? || [] of String
        ValueChecker.check_entries(declaration, items, checking) unless auto
      elsif !auto
        (node_type.items[field]? || node_type.types[field]?).try { |types| ValueChecker.check(declaration, types) }
      end

      ValueChecker.empty(node_type, field, declaration) if value.kind.empty?
    end

    private def custom_step(declared : Declared) : Nil
      rule, declaration = declared.rule, declared.declaration
      declaration.values.each do |value|
        next unless Functions.reading?(value)

        rule.selectors.each do |selector|
          checking = Functions::Checking.new(@selectors.named_type_of(selector), @selectors)
          Functions.check(value, checking)
          keyword = Functions.given(value, checking).try(&.node) || next
          raise CustomNodeError.new(value.position, declaration.property, Domain::Naming.article(keyword))
        end
      end
      add_step(declared, Action::Custom, Layers::PHASE_CUSTOM, nil, false)
    end

    private def child_step(declared : Declared, child : Domain::NodeType, list : Bool) : Nil
      declaration = declared.declaration
      ChildNodes.check(declaration, child, list, @selectors)
      check_keys(declared)
      value = declaration.value
      cleared = JSON::Any.new(nil) if value.kind.null?
      add_step(declared, Action::Child, Layers::PHASE_BUILD, cleared, value.auto?)
    end

    private def marked(rule : Syntax::Rule, declaration : Syntax::Declaration) : Domain::NodeType?
      @selectors.given_on(rule) { |node_type| node_type if node_type.mark?(declaration.property) }
    end

    private def referenced(rule : Syntax::Rule, declaration : Syntax::Declaration) : Domain::NodeType?
      @selectors.given_on(rule) do |node_type|
        field = node_type.field(declaration.property)
        node_type if field && node_type.references.has_key?(field)
      end
    end

    private def check_keys(declared : Declared) : Nil
      declared.declaration.values.each do |value|
        key = value.key || next
        next unless key.kind.call?

        declared.rule.selectors.each do |selector|
          Functions.check(key, Functions::Checking.new(@selectors.named_type_of(selector), @selectors))
        end
      end
    end

    private record Declared, rule : Syntax::Rule, declaration : Syntax::Declaration, outer : ResolvedOrder

    private def add_step(
      declared : Declared,
      action : Action,
      phase : String,
      value : JSON::Any?,
      auto : Bool,
    ) : Nil
      declaration = declared.declaration
      order = @layers.resolve(declared.outer, declaration.order)
      name = declaration.property
      @steps << Step.new(declared.rule, declaration, action, name, Domain::Names.id(name), value,
        @layers.value(order, phase), @layers.name(order, phase), order.global ? nil : order.tier, @steps.size, auto,
        phase == Layers::PHASE_BUILD)
    end

    private def phase(rule : Syntax::Rule, declaration : Syntax::Declaration?) : String
      built = declaration.nil? || marked(rule, declaration) || referenced(rule, declaration) ||
              ChildNodes.held(@schema, @selectors, rule, declaration)

      built ? Layers::PHASE_BUILD : Layers::PHASE_CONFIGURE
    end
  end
end
