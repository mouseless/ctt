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
      @defaults : Hash(String, Syntax::OrderSpec),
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
        selector.compounds.any? { |compound| compound.filters.any?(&.is_a?(Filters::ReferenceFilter)) }
      end
    end

    private def collect(target : Syntax::Target, steps : Array(Step), rules : Array(TracedRule)) : Nil
      base = @layers.resolve(@layers.resolve(Layers::BUILT_IN, @defaults[target.kind]?), target.order)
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
      child_node(rule, declaration).try { |child| return build_child(rule, declaration, child, order, steps) }
      raise Diagnostics::NotSupportedError.new(value.position, value.text) if value.kind.block?

      mark = marked(rule, declaration)
      auto = ValueChecker.auto?(value)
      ValueChecker.check_names(declaration)
      id = Domain::Naming.key(declaration.property) == Domain::Node::ID_ATTRIBUTE
      # A block gives the node it builds its ID, with the build, so build
      # rules find it; any other rule can't.
      edited = id && !rule.block
      rule.selectors.each do |selector|
        kind = @selectors.kind_of(selector)
        raise IdEditedError.new(declaration.position) if edited && kind.nil?

        kinds_given(kind, declaration).each { |given, field| check_field(given, field, declaration, edited, auto) }
      end

      configured = @layers.resolve(order, declaration.order)
      given = ValueChecker.given(declaration) unless auto
      action, phase = mark ? {Action::Mark, Layers::BUILD} : {Action::Field, Layers::CONFIGURE}
      phase = Layers::BUILD if id
      action = Action::Function if value.kind.call?
      steps << step(rule, declaration, action, given, configured, phase, steps.size, auto)
    end

    # The kind of the child node a declaration gives, if it gives one: by
    # the kinds its selectors name, or any kind for a selector naming none.
    private def child_node(rule : Syntax::Rule, declaration : Syntax::Declaration) : Domain::Kind?
      schema = @schema || return nil
      rule.selectors.each do |selector|
        kinds = @selectors.kind_of(selector).try { |kind| [kind] } || schema.kinds.values
        kinds.each do |kind|
          name = kind.field(declaration.property).try { |field| kind.nodes[field]? } || next
          return schema.kinds[name]
        end
      end
    end

    # The kinds a declaration gives its attribute to, with the attribute's
    # field on each: the selector's kind, which must have it, or for a
    # selector naming none, every kind that has it.
    private def kinds_given(kind : Domain::Kind?, declaration : Syntax::Declaration) : Array({Domain::Kind, String})
      unless kind
        kinds = @schema.try(&.kinds.values) || [] of Domain::Kind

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
      kind : Domain::Kind,
      field : String,
      declaration : Syntax::Declaration,
      edited : Bool,
      auto : Bool,
    ) : Nil
      value = declaration.value
      # Only a kind declaring the ID holds one, given and read-only.
      raise IdEditedError.new(declaration.position) if edited
      if kind.children.any? { |child| child[0] == field }
        raise ChildrenFieldError.new(declaration.position, declaration.property)
      end

      raise ReferenceFieldError.new(declaration.position, declaration.property) if kind.references.has_key?(field)

      if value.kind.call?
        raise ExcludeOnSingleError.new(value.position, declaration.property) unless kind.items.has_key?(field)
      end

      (kind.items[field]? || kind.types[field]?).try { |types| ValueChecker.check(declaration, types) } unless auto
      ValueChecker.empty(kind, field, declaration) if value.kind.empty?
    end

    # `ui-route: auto;`, `{ ... }` or `none;`: a child node, built in the
    # build phase; a block's declarations are a rule of their own.
    private def build_child(
      rule : Syntax::Rule,
      declaration : Syntax::Declaration,
      child : Domain::Kind,
      order : ResolvedOrder,
      steps : Array(Step),
    ) : Nil
      value = declaration.value
      auto = ValueChecker.auto?(value)
      raise ExcludeOnSingleError.new(value.position, declaration.property) if value.kind.call?
      raise Diagnostics::NotSupportedError.new(value.position, "empty on a child node") if value.kind.empty?
      unless auto || value.kind.null? || value.kind.block?
        raise TypeMismatchError.new(
          value.position,
          declaration.property,
          [child.keyword],
          Domain::Naming.article(ValueChecker::LITERALS[value.kind]),
        )
      end

      built = @layers.resolve(order, declaration.order)
      cleared = JSON::Any.new(nil) if value.kind.null?
      steps << step(rule, declaration, Action::Child, cleared, built, Layers::BUILD, steps.size, auto)
    end

    # The kind a declaration gives a mark on, if it gives one: one its
    # selectors name, or any kind for a selector naming none.
    private def marked(rule : Syntax::Rule, declaration : Syntax::Declaration) : Domain::Kind?
      schema = @schema || return nil
      rule.selectors.each do |selector|
        kinds = @selectors.kind_of(selector).try { |kind| [kind] } || schema.kinds.values
        kinds.find(&.mark?(declaration.property)).try { |kind| return kind }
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
        @layers.name(order, phase), order.global ? nil : order.tier, sequence, auto, phase == Layers::BUILD)
    end

    # Marks and child nodes build what exists; every other declaration
    # configures it.
    private def phase(rule : Syntax::Rule, declaration : Syntax::Declaration?) : String
      built = declaration.nil? || marked(rule, declaration) || child_node(rule, declaration)

      built ? Layers::BUILD : Layers::CONFIGURE
    end
  end
end
