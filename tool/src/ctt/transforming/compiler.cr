require "../diagnostics/collecting"

module Ctt::Transforming
  # Prepare's last step: checks every rule against the schema, and places
  # every declaration by its order, into a Program.
  class Compiler
    include Diagnostics::Collecting

    @steps = [] of Step
    @rules = [] of TracedRule

    def initialize(
      @bundle : Loading::Bundle,
      @schema : Domain::Schema?,
      @layers : Layers,
    )
      @selectors = SelectorChecker.new(@schema)
    end

    # Steps apply by order, then in the order they were written.
    def compile : Program
      @bundle.targets.each { |target| checking { collect(target) } }
      @steps.sort_by! { |step| {step.key, step.sequence} }

      warnings = @bundle.warnings + @layers.warnings + @selectors.warnings + OrderWarnings.new(@steps).warnings

      Program.new(@steps, @rules, warnings)
    end

    # Whether a rule's matches can change during the run.
    private def changing?(rule : Syntax::Rule) : Bool
      return true unless OrderWarnings.attribute_reads(rule).empty?

      rule.selectors.any? do |selector|
        selector.compounds.any? { |compound| compound.simple_selectors.any?(&.is_a?(Selectors::AttributeNodeSelector)) }
      end
    end

    private def collect(target : Syntax::Target) : Nil
      base = @layers.resolve(Layers::BUILT_IN, target.order)
      target.rules.each { |rule| checking { compile_rule(rule, base) } }
    end

    # A rule's checks first; then each declaration on its own, so one wrong
    # declaration doesn't hide another.
    private def compile_rule(rule : Syntax::Rule, base : ResolvedOrder) : Nil
      @selectors.check(rule)
      order = rule.orders.reduce(base) { |outer, spec| @layers.resolve(outer, spec) }
      first = @layers.name(order, phase(rule, rule.declarations.first?))
      @rules << TracedRule.new(rule, first, changing?(rule))
      rule.declarations.each { |declaration| checking { field(Declared.new(rule, declaration, order)) } }
    end

    # `class#order { note: "shipped"; }`: a node's own field, in the
    # configure phase; a mark, `entity: auto;`, in the build phase.
    private def field(declared : Declared) : Nil
      rule, declaration = declared.rule, declared.declaration
      held = ChildNodes.held(@schema, @selectors, rule, declaration)
      held.try { |child, list| return child_step(declared, child, list) }

      auto = check_declaration(rule, declaration)
      # A value a call gives is read on each node when the step runs.
      given = ValueChecker.given(declaration) unless auto || ValueChecker.computed?(declaration)

      add_step(declared, action(rule, declaration), phase(rule, declaration), given, auto)
    end

    # Checks a declaration on each node type its rule gives it to; whether
    # it's `auto`.
    private def check_declaration(rule : Syntax::Rule, declaration : Syntax::Declaration) : Bool
      value = declaration.value
      block_on_data(rule, declaration) if value.kind.block?

      auto = ValueChecker.auto?(value)
      ValueChecker.check_names(declaration)
      # A node takes its ID from its key, never from a rule or a block.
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

    # A list function's call gives a ref its nodes, or edits a list; any
    # other value a mark or a field.
    private def action(rule : Syntax::Rule, declaration : Syntax::Declaration) : Action
      value = declaration.value
      if value.kind.call? && !Functions.value?(value)
        return referenced(rule, declaration) ? Action::Ref : Action::Function
      end

      marked(rule, declaration) ? Action::Mark : Action::Field
    end

    # A node's `{ ... }` on an attribute holding data, `flag: { ... }` on a
    # boolean, fails as the wrong type; on any other, it isn't built yet.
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

    # The node types a declaration gives its attribute to, with the attribute's
    # field on each.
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

    # `empty`'s value comes per node, from its node type, when the step runs.
    private def check_field(
      node_type : Domain::NodeType,
      field : String,
      declaration : Syntax::Declaration,
      named : Domain::NodeType?,
    ) : Nil
      value = declaration.value
      # Only a node type declaring the ID holds one, given and read-only.
      raise IdEditedError.new(declaration.position, declaration.property) if @schema.try(&.id?(declaration.property))

      auto = ValueChecker.auto?(value)
      return Refs.check(node_type, field, declaration, auto, @selectors) if node_type.references.has_key?(field)

      if Functions.value?(value)
        Functions.check_value(value, named, @schema)
        @schema.try { |schema| ValueChecker.check_call(declaration, value, node_type, field, schema) }
      elsif value.kind.call?
        # A node function gives only a ref its nodes so far.
        function = Functions.list(value) || Functions.unbuilt(value)
        function.check(declaration, node_type.items[field]?, @selectors)
      end

      if node_type.hash?(field)
        ValueChecker.check_entries(declaration, node_type.items[field]? || [] of String, named, @schema) unless auto
      elsif !auto
        (node_type.items[field]? || node_type.types[field]?).try { |types| ValueChecker.check(declaration, types) }
      end

      ValueChecker.empty(node_type, field, declaration) if value.kind.empty?
    end

    # A block's declarations are a rule of their own.
    private def child_step(declared : Declared, child : Domain::NodeType, list : Bool) : Nil
      declaration = declared.declaration
      ChildNodes.check(declaration, child, list, @selectors)
      check_keys(declared)
      value = declaration.value
      cleared = JSON::Any.new(nil) if value.kind.null?
      # The node type's name, `tag`, adds an entry; `ChildNodes` checked it.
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

    # A call giving a child node's key reads the rule's node.
    private def check_keys(declared : Declared) : Nil
      declared.declaration.values.each do |value|
        key = value.key || next
        next unless key.kind.call?

        declared.rule.selectors.each do |selector|
          Functions.check_value(key, @selectors.named_type_of(selector), @schema)
        end
      end
    end

    # A declaration in its rule, `outer` the rule's order.
    private record Declared, rule : Syntax::Rule, declaration : Syntax::Declaration, outer : ResolvedOrder

    # Placed by its declaration's order, then in written order.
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

    # Marks, child nodes and refs build what exists; every other
    # declaration configures it.
    private def phase(rule : Syntax::Rule, declaration : Syntax::Declaration?) : String
      built = declaration.nil? || marked(rule, declaration) || referenced(rule, declaration) ||
              ChildNodes.held(@schema, @selectors, rule, declaration)

      built ? Layers::PHASE_BUILD : Layers::PHASE_CONFIGURE
    end
  end
end
