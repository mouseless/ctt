require "../diagnostics/collecting"

module Ctt::Transforming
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

      warnings = @bundle.warnings + @layers.warnings + @selectors.warnings + OrderWarnings.new(steps).warnings

      Program.new(steps, rules, warnings)
    end

    # Whether a rule's matches can change during the run: its selectors read
    # attributes, or child nodes.
    private def changing?(rule : Syntax::Rule) : Bool
      return true unless OrderWarnings.attribute_reads(rule).empty?

      rule.selectors.any? do |selector|
        selector.compounds.any? { |compound| compound.simple_selectors.any?(&.is_a?(Selectors::AttributeNodeSelector)) }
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

    # `class#order { note: "shipped"; }`: a node's own field, in the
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
      # A node takes its ID from its key, never from a rule or a block.
      edited = id
      rule.selectors.each do |selector|
        node_type = @selectors.node_type_of(selector)
        raise IdEditedError.new(declaration.position, declaration.property) if edited && node_type.nil?

        node_types_given(node_type, declaration).each do |given, field|
          check_field(given, field, declaration, edited, auto)
        end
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
      node_type = given_on(rule) { |given| data_types(given, declaration.property) }
      types = node_type.try { |found| data_types(found, declaration.property) }
      raise Diagnostics::NotSupportedError.new(value.position, value.text) unless types

      raise TypeMismatchError.new(value.position, declaration.property, types - [ValueChecker::JSON_NULL], "a node")
    end

    # The JSON types of an attribute holding data, not a ref.
    private def data_types(node_type : Domain::NodeType, name : String) : Array(String)?
      field = node_type.field(name) || return nil
      return nil if node_type.references.has_key?(field)

      node_type.types[field]?
    end

    # The node types a declaration gives its attribute to, with the attribute's
    # field on each: the selector's node type, which must have it, or for a
    # selector naming none, every node type that has it.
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
        node_type.fields.map { |known| Domain::Naming.kebab(known) },
      )

      [{node_type, field}]
    end

    # A declaration's value against one node type's field; `empty`'s value comes
    # per node, from its node type, when the step runs.
    private def check_field(
      node_type : Domain::NodeType,
      field : String,
      declaration : Syntax::Declaration,
      edited : Bool,
      auto : Bool,
    ) : Nil
      value = declaration.value
      # Only a node type declaring the ID holds one, given and read-only.
      raise IdEditedError.new(declaration.position, declaration.property) if edited

      return Refs.check(node_type, field, declaration, auto, @selectors) if node_type.references.has_key?(field)

      list_function(value).check(declaration, node_type.items[field]?, @selectors) if value.kind.call?
      unless auto
        (node_type.items[field]? || node_type.types[field]?).try { |types| ValueChecker.check(declaration, types) }
      end
      ValueChecker.empty(node_type, field, declaration) if value.kind.empty?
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
      ChildNodes.check(declaration, child, list, @selectors)
      value = declaration.value
      built = @layers.resolve(order, declaration.order)
      cleared = JSON::Any.new(nil) if value.kind.null?
      # The node type's name, `tag`, adds an entry; `ChildNodes` checked it.
      auto = value.kind.name? && value.text == ValueChecker::AUTO
      steps << step(rule, declaration, Action::Child, cleared, built, Layers::PHASE_BUILD, steps.size, auto)
    end

    # The node type a declaration gives a mark on, if it gives one.
    private def marked(rule : Syntax::Rule, declaration : Syntax::Declaration) : Domain::NodeType?
      given_on(rule) { |node_type| node_type.mark?(declaration.property) }
    end

    # The node type a declaration gives a ref on, if it gives one.
    private def referenced(rule : Syntax::Rule, declaration : Syntax::Declaration) : Domain::NodeType?
      given_on(rule) do |node_type|
        node_type.field(declaration.property).try { |field| node_type.references.has_key?(field) }
      end
    end

    # The first node type passing the block that a rule's selectors name, or any
    # node type for a selector naming none.
    private def given_on(rule : Syntax::Rule, & : Domain::NodeType -> _) : Domain::NodeType?
      schema = @schema || return nil
      rule.selectors.each do |selector|
        node_types = @selectors.node_type_of(selector).try { |node_type| [node_type] } || schema.node_types.values
        node_types.each { |node_type| return node_type if yield node_type }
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
