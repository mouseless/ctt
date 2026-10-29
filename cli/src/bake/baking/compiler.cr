module Bake::Baking
  # Prepare's last step: checks every rule against the definitions and the
  # metamodel, and places every declaration by its order, into a Program.
  class Compiler
    ANNOTATIONS = "annotations"
    ADD         = "add"
    REMOVE      = "remove"
    VERBS       = {ADD => "added", REMOVE => "removed"}

    @defined : Set(String)
    @kinds : Set(String)

    def initialize(@bundle : Loading::Bundle, @metamodel : Domain::Metamodel?, @layers : Layers, @defaults : Hash(String, Syntax::OrderSpec))
      @defined = @bundle.definitions.map(&.name).to_set
      @kinds = (@metamodel.try(&.keywords) || [] of String).to_set
    end

    # Edits apply by order, then in the order they were written.
    def compile : Program
      steps = [] of Step
      rules = [] of TracedRule
      @bundle.targets.each { |target| collect(target, steps, rules) }
      steps.sort_by! { |step| {step.value, step.sequence} }

      Program.new(steps, rules, @layers.warnings)
    end

    private def collect(target : Syntax::Target, steps : Array(Step), rules : Array(TracedRule)) : Nil
      raise Diagnostics::SheetError.new(target.position, "'#{target.kind}' is not supported yet") unless target.kind == ANNOTATIONS

      base = @layers.resolve(@layers.resolve(Layers::BUILT_IN, @defaults[target.kind]?), target.order)
      target.rules.each do |rule|
        check(rule)
        order = @layers.resolve(base, rule.order)
        rules << TracedRule.new(rule, @layers.name(order, phase(rule.declarations.first?)))
        rule.declarations.each do |declaration|
          declared = @layers.resolve(order, declaration.order)
          phase = phase(declaration)
          name = Domain::Naming.pascal(declaration.value)
          steps << Step.new(rule, declaration, name, Domain::Names.id(name), @layers.value(declared, phase), @layers.name(declared, phase), steps.size)
        end
      end
    end

    # `add` and `remove` build what exists; every other declaration configures
    # it.
    private def phase(declaration : Syntax::Declaration?) : String
      declaration.nil? || VERBS.has_key?(declaration.property) ? Layers::BUILD : Layers::CONFIGURE
    end

    private def check(rule : Syntax::Rule) : Nil
      rule.selectors.each { |selector| check_kinds(selector) }
      if rule.selectors.any?(&.compounds.last.element)
        raise Diagnostics::SheetError.new(rule.position, "editing an annotation is not supported yet")
      end

      rule.declarations.each do |declaration|
        unless VERBS.has_key?(declaration.property)
          raise Diagnostics::SheetError.new(declaration.position,
            "'#{declaration.property}' can't be set on a member; use add or remove to place an annotation")
        end

        unless @defined.includes?(declaration.value)
          raise Diagnostics::SheetError.new(declaration.value_position, "unknown annotation '#{declaration.value}'")
        end
      end
    end

    # Kinds come from the metamodel; `:member` is any kind.
    private def check_kinds(selector : Syntax::Selector) : Nil
      selector.compounds.each do |compound|
        compound.filters.each do |filter|
          next unless filter.is_a?(Filters::KindFilter)
          next if filter.name == Filters::KindFilter::ANY || @kinds.includes?(filter.name)

          raise Diagnostics::SheetError.new(filter.position, "unknown kind '#{filter.name}'#{Diagnostics::Hint.for(filter.name, @kinds)}")
        end
      end
    end
  end
end
