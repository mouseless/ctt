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
      properties = @bundle.targets.flat_map(&.rules).flat_map(&.declarations).map(&.property)
      ruled = properties.select { |name| Domain::Naming.custom?(name) }
      @selectors.customs = Functions::Customs.new(ruled.to_set + @config.keys.to_set, ruled.to_set, @config)
    end

    def compile : Program
      blocks = [] of Int32
      @bundle.targets.each_with_index do |target, block|
        before = @steps.size
        checking { collect(target) }
        (@steps.size - before).times { blocks << block }
      end
      @steps = written(@steps, blocks).sort_by! { |step| {step.key, step.sequence} }

      warnings = @bundle.warnings + @layers.warnings + @selectors.warnings + OrderWarnings.new(@steps, @selectors).warnings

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
        Places.rewrite(written, @selectors).each { |rule| checking { compile_rule(rule, base) } }
      end
    end

    private def compile_rule(rule : Syntax::Rule, base : ResolvedOrder) : Nil
      @selectors.check(rule)
      order = rule.orders.reduce(base) { |outer, spec| @layers.resolve(outer, spec) }
      first = @layers.name(order, first_phase(rule))
      @rules << TracedRule.new(rule, first, changing?(rule))
      rule.declarations.each { |declaration| checking { compile_declaration(Declared.new(rule, declaration, order)) } }
    end

    private def compile_declaration(declared : Declared) : Nil
      rule, declaration = declared.rule, declared.declaration
      return custom_step(declared) if Domain::Naming.custom?(declaration.property)

      held = ChildNodes.held(@schema, @selectors, rule, declaration)
      held.try { |child, list| return child_step(declared, child, list) }

      auto = ValueChecker.auto?(declaration.value)
      Fields.check(rule, declaration, @selectors)
      given = ValueChecker.given(declaration) unless auto || ValueChecker.computed?(declaration)
      marked, referenced = marked(rule, declaration), referenced(rule, declaration)
      phase = marked || referenced ? Phase::Build : Phase::Configure

      add_step(declared, action(declaration.value, marked, referenced), phase, given, auto)
    end

    private def action(value : Syntax::Value, marked : Domain::NodeType?, referenced : Domain::NodeType?) : Action
      if value.kind.call?
        return Action::Ref if referenced
        return Action::Function unless Functions.reading?(value)
      end

      marked ? Action::Mark : Action::Field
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
      add_step(declared, Action::Custom, Phase::Custom, nil, false)
    end

    private def child_step(declared : Declared, child : Domain::NodeType, list : Bool) : Nil
      declaration = declared.declaration
      named = declared.rule.selectors.first?.try { |selector| @selectors.named_type_of(selector) }
      ChildNodes.check(declaration, child, list, @selectors, named)
      check_keys(declared)
      value = declaration.value
      cleared = JSON::Any.new(nil) if value.kind.null?
      add_step(declared, Action::Child, Phase::Build, cleared, value.auto?)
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
      phase : Phase,
      value : JSON::Any?,
      auto : Bool,
    ) : Nil
      declaration = declared.declaration
      order = @layers.resolve(declared.outer, declaration.order)
      name = declaration.property
      @steps << Step.new(
        rule: declared.rule,
        declaration: declaration,
        action: action,
        phase: phase,
        name: name,
        name_id: Domain::Names.id(name),
        value: value,
        key: @layers.value(order, phase),
        order: @layers.name(order, phase),
        tier: order.global ? nil : order.tier,
        sequence: @steps.size,
        auto: auto,
      )
    end

    private def first_phase(rule : Syntax::Rule) : Phase
      declaration = rule.declarations.first?
      built = declaration.nil? || marked(rule, declaration) || referenced(rule, declaration) ||
              ChildNodes.held(@schema, @selectors, rule, declaration)

      built ? Phase::Build : Phase::Configure
    end
  end
end
