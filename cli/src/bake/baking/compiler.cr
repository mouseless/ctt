require "../diagnostics/collecting"

module Bake::Baking
  # Prepare's last step: checks every rule against the schema, and places
  # every declaration by its order, into a Program.
  class Compiler
    include Diagnostics::Collecting

    def initialize(
      @bundle : Loading::Bundle,
      @schema : Domain::Schema?,
      @layers : Layers,
    )
      @selectors = SelectorChecker.new(@schema)
    end

    # Steps apply by order, then in the order they were written.
    def compile : Program
      steps = [] of Step
      rules = [] of TracedRule
      @bundle.targets.each { |target| checking { collect(target, steps, rules) } }
      steps.sort_by! { |step| {step.key, step.sequence} }

      Program.new(steps, rules, @bundle.warnings + @layers.warnings + OrderWarnings.new(steps).warnings)
    end

    # Whether a rule's matches can change during the run: its selectors read
    # attributes, or child nodes.
    private def changing?(rule : Syntax::Rule) : Bool
      return true unless OrderWarnings.attribute_reads(rule).empty?

      rule.selectors.any? do |selector|
        selector.compounds.any? { |compound| compound.filters.any?(&.is_a?(Selectors::AttributeNodeSelector)) }
      end
    end

    private def collect(target : Syntax::Target, steps : Array(Step), rules : Array(TracedRule)) : Nil
      base = @layers.resolve(Layers::BUILT_IN, target.order)
      target.rules.each { |rule| checking { compile_rule(rule, base, steps, rules) } }
    end

    # A rule's checks first; then each declaration on its own, so one wrong
    # declaration doesn't hide another.
    private def compile_rule(
      rule : Syntax::Rule,
      base : ResolvedOrder,
      steps : Array(Step),
      rules : Array(TracedRule),
    ) : Nil
      @selectors.check(rule)
      order = rule.orders.reduce(base) { |outer, spec| @layers.resolve(outer, spec) }
      first = @layers.name(order, phase(rule, rule.declarations.first?))
      rules << TracedRule.new(rule, first, changing?(rule))
      rule.declarations.each { |declaration| checking { field(rule, declaration, order, steps) } }
    end

    # `type#order { note: "shipped"; }`: a node's own field, in the
    # configure phase; a mark, `entity: auto;`, in the build phase.
    private def field(
      rule : Syntax::Rule,
      declaration : Syntax::Declaration,
      order : ResolvedOrder,
      steps : Array(Step),
    ) : Nil
      value = declaration.value
      held = ChildNodes.held(@schema, @selectors, rule, declaration)
      held.try { |child, list| return child_step(rule, declaration, child, list, order, steps) }
      block_on_data(rule, declaration) if value.kind.block?

      mark = marked(rule, declaration)
      auto = ValueChecker.auto?(value)
      ValueChecker.check_names(declaration)
      id = @schema.try { |schema| Domain::Naming.key(declaration.property) == Domain::Naming.key(schema.id) } || false
      # A block gives the node it builds its ID, with the build, so build
      # rules find it; any other rule can't.
      edited = id && !rule.block
      rule.selectors.each do |selector|
        kind = @selectors.kind_of(selector)
        raise IdEditedError.new(declaration.position, declaration.property) if edited && kind.nil?

        kinds_given(kind, declaration).each { |given, field| check_field(given, field, declaration, edited, auto) }
      end

      configured = @layers.resolve(order, declaration.order)
      given = ValueChecker.given(declaration) unless auto
      action, phase = mark ? {Action::Mark, Layers::PHASE_BUILD} : {Action::Field, Layers::PHASE_CONFIGURE}
      phase = Layers::PHASE_BUILD if id || referenced(rule, declaration)
      action = Action::Function if value.kind.call?
      action = Action::Ref if value.kind.call? && referenced(rule, declaration)
      steps << step(rule, declaration, action, given, configured, phase, steps.size, auto)
    end

    # A node's `{ ... }` on an attribute holding data, `flag: { ... }` on a
    # boolean, fails as the wrong type; on any other, it isn't built yet.
    private def block_on_data(rule : Syntax::Rule, declaration : Syntax::Declaration) : NoReturn
      value = declaration.value
      kind = given_on(rule) { |given| data_types(given, declaration.property) }
      types = kind.try { |found| data_types(found, declaration.property) }
      raise Diagnostics::NotSupportedError.new(value.position, value.text) unless types

      raise TypeMismatchError.new(value.position, declaration.property, types - [ValueChecker::JSON_NULL], "a node")
    end

    # The JSON types of an attribute holding data, not a ref.
    private def data_types(kind : Domain::NodeType, name : String) : Array(String)?
      field = kind.field(name) || return nil
      return nil if kind.references.has_key?(field)

      kind.types[field]?
    end

    # The kinds a declaration gives its attribute to, with the attribute's
    # field on each: the selector's kind, which must have it, or for a
    # selector naming none, every kind that has it.
    private def kinds_given(kind : Domain::NodeType?, declaration : Syntax::Declaration) : Array({Domain::NodeType, String})
      unless kind
        kinds = @schema.try(&.kinds.values) || [] of Domain::NodeType

        return kinds.compact_map { |any| any.field(declaration.property).try { |field| {any, field} } }
      end

      field = kind.field(declaration.property) || raise UnknownAttributeError.new(
        declaration.position,
        kind.keyword,
        declaration.property,
        kind.fields.map { |known| Domain::Naming.kebab(known) },
      )

      [{kind, field}]
    end

    # A declaration's value against one kind's field; `empty`'s value comes
    # per node, from its kind, when the step runs.
    private def check_field(
      kind : Domain::NodeType,
      field : String,
      declaration : Syntax::Declaration,
      edited : Bool,
      auto : Bool,
    ) : Nil
      value = declaration.value
      # Only a kind declaring the ID holds one, given and read-only.
      raise IdEditedError.new(declaration.position, declaration.property) if edited

      return Refs.check(kind, field, declaration, auto, @selectors) if kind.references.has_key?(field)

      list_function(value).check(declaration, kind.items[field]?) if value.kind.call?
      (kind.items[field]? || kind.types[field]?).try { |types| ValueChecker.check(declaration, types) } unless auto
      ValueChecker.empty(kind, field, declaration) if value.kind.empty?
    end

    # The list function a call names; a node function gives only a ref
    # its nodes so far.
    private def list_function(call : Syntax::Value) : Functions::ListFunction
      Functions::LISTS[call.text]? || raise Diagnostics::NotSupportedError.new(call.position, "#{call.text}()")
    end

    # A child node's step, in the build phase; a block's declarations are a
    # rule of their own.
    private def child_step(
      rule : Syntax::Rule,
      declaration : Syntax::Declaration,
      child : Domain::NodeType,
      list : Bool,
      order : ResolvedOrder,
      steps : Array(Step),
    ) : Nil
      ChildNodes.check(declaration, child, list)
      value = declaration.value
      built = @layers.resolve(order, declaration.order)
      cleared = JSON::Any.new(nil) if value.kind.null?
      auto = ValueChecker.auto?(value)
      steps << step(rule, declaration, Action::Child, cleared, built, Layers::PHASE_BUILD, steps.size, auto)
    end

    # The kind a declaration gives a mark on, if it gives one.
    private def marked(rule : Syntax::Rule, declaration : Syntax::Declaration) : Domain::NodeType?
      given_on(rule) { |kind| kind.mark?(declaration.property) }
    end

    # The kind a declaration gives a ref on, if it gives one.
    private def referenced(rule : Syntax::Rule, declaration : Syntax::Declaration) : Domain::NodeType?
      given_on(rule) { |kind| kind.field(declaration.property).try { |field| kind.references.has_key?(field) } }
    end

    # The first kind passing the block that a rule's selectors name, or any
    # kind for a selector naming none.
    private def given_on(rule : Syntax::Rule, & : Domain::NodeType -> _) : Domain::NodeType?
      schema = @schema || return nil
      rule.selectors.each do |selector|
        kinds = @selectors.kind_of(selector).try { |kind| [kind] } || schema.kinds.values
        kinds.each { |kind| return kind if yield kind }
      end
    end

    # A step, placed by its order in its phase.
    private def step(
      rule : Syntax::Rule,
      declaration : Syntax::Declaration,
      action : Action,
      value : JSON::Any?,
      order : ResolvedOrder,
      phase : String,
      sequence : Int32,
      auto : Bool,
    ) : Step
      name = declaration.property
      Step.new(rule, declaration, action, name, Domain::Names.id(name), value, @layers.value(order, phase),
        @layers.name(order, phase), order.global ? nil : order.tier, sequence, auto, phase == Layers::PHASE_BUILD)
    end

    # Marks, child nodes and refs build what exists; every other
    # declaration configures it.
    private def phase(rule : Syntax::Rule, declaration : Syntax::Declaration?) : String
      built = declaration.nil? || marked(rule, declaration) || referenced(rule, declaration) ||
              ChildNodes.held(@schema, @selectors, rule, declaration)

      built ? Layers::PHASE_BUILD : Layers::PHASE_CONFIGURE
    end
  end
end
