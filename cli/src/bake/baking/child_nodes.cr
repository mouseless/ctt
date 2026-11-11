module Bake::Baking
  # A child node, single or a list's item, from both ends: which kind a
  # declaration builds and what values it takes, as the compiler checks it,
  # and what its step does to a node, as the program runs.
  module ChildNodes
    # The kind of the child node a declaration gives, if it gives one, and
    # whether it's a list's item: by the kinds its selectors name, or any
    # kind for a selector naming none.
    def self.held(
      schema : Domain::Schema?,
      selectors : SelectorChecker,
      rule : Syntax::Rule,
      declaration : Syntax::Declaration,
    ) : {Domain::Kind, Bool}?
      schema = schema || return nil
      rule.selectors.each do |selector|
        kinds = selectors.kind_of(selector).try { |kind| [kind] } || schema.kinds.values
        kinds.each do |kind|
          field = kind.field(declaration.property) || next
          name = kind.held(field) || next
          return {schema.kinds[name], kind.list?(field)}
        end
      end
    end

    # `ui-route: auto;`, `{ ... }` or `none;`; a list takes items,
    # `{ ... }, { ... }`, only.
    def self.check(declaration : Syntax::Declaration, child : Domain::Kind, list : Bool) : Nil
      value = declaration.value
      raise ChildrenFieldError.new(declaration.position, declaration.property) if list && !value.kind.block?

      auto = ValueChecker.auto?(value)
      Functions::BUILT[value.text].check(declaration, nil) if value.kind.call?
      raise Diagnostics::NotSupportedError.new(value.position, "empty on a child node") if value.kind.empty?

      return if auto || value.kind.null? || value.kind.block?

      raise TypeMismatchError.new(
        value.position,
        declaration.property,
        [child.keyword],
        Domain::Naming.article(ValueChecker::LITERALS[value.kind]),
      )
    end

    # In a single attribute, `auto` builds the node unless it's there, a
    # block renews it, a fresh node its declarations then configure, and
    # `none` clears it. In a list, each block adds an item.
    def self.run(
      step : Step,
      node : Domain::Node,
      tree : Domain::Tree,
      index : NodeIndex,
      trace : Trace,
      errors : Array(Error),
    ) : Nil
      field = node.kind.field(step.name) || return
      kind = tree.schema.try(&.kinds[node.kind.held(field) || return]?) || return
      values = step.declaration.values
      return add(step, node, field, kind, tree, index, trace) if node.kind.list?(field)

      if values.size > 1
        return errors << TooManyValuesError.new(step.declaration.value.position, step.name, values.size, node)
      end

      existing = node.child(step.name)
      cleared = step.value.try(&.raw.nil?)
      if (step.auto && existing) || (cleared && !existing)
        return trace.record(node, step, Output::Explainer::ADDED, unchanged: true)
      end

      if existing
        tree.detach(existing)
        index.remove(existing)
      end

      built = tree.build(kind, node, field) unless cleared
      # A renewed node keeps its ID, unless its block gives one later.
      if (child = built) && (old = existing) && !old.given_id.empty?
        child.edit_field(Domain::Node::ID_ATTRIBUTE, JSON::Any.new(old.given_id))
      end
      built.try { |child| index.add(child) }
      trace.record(node, step, built ? Output::Explainer::ADDED : Output::Explainer::REMOVED)
    end

    # `{ ... }, { ... }`: an item per block, each its block's own.
    private def self.add(
      step : Step,
      node : Domain::Node,
      field : String,
      kind : Domain::Kind,
      tree : Domain::Tree,
      index : NodeIndex,
      trace : Trace,
    ) : Nil
      step.declaration.values.each do |value|
        index.add(tree.build(kind, node, field, value.position))
        trace.record(node, step, Output::Explainer::ADDED)
      end
    end
  end
end
