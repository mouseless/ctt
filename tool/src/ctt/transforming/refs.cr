module Ctt::Transforming
  # A ref, single or a list, from both ends: as the compiler checks it, and
  # as the program runs.
  module Refs
    # A single ref, as messages name its type.
    TYPE = "ref"

    # Nodes, from a node function's call, `auto`, `none`, and `empty` only
    # as a list; a single one has no empty value. A literal is the wrong
    # type.
    def self.check(
      node_type : Domain::NodeType,
      field : String,
      declaration : Syntax::Declaration,
      auto : Bool,
      selectors : SelectorChecker,
    ) : Nil
      value = declaration.value
      if value.kind.empty? && !node_type.items.has_key?(field)
        raise NoEmptyValueError.new(value.position, declaration.property, TYPE)
      end
      return if auto || value.kind.null? || value.kind.empty?

      pointed = Domain::Naming.kebab(node_type.references[field])
      if function = Functions.list(value)
        return function.check(declaration, node_type.items.has_key?(field) ? [pointed] : nil, selectors, nodes: true)
      end
      return Functions.check_nodes(value, selectors) if value.kind.call?

      raise TypeMismatchError.new(value.position, declaration.property, [pointed], ValueChecker.describe(value))
    end

    # The nodes a call gives from the node: a single ref takes one, of its
    # node type, and a list joins them to its own, each kept once.
    def self.run(step : Step, node : Domain::Node, state : RunState) : Nil
      errors = state.errors
      field = node.node_type.field(step.name) || return
      node_type = Domain::Naming.kebab(node.node_type.references[field])
      value = step.declaration.value
      return remove(step, node, field, state.trace) if Functions::LISTS.has_key?(value.text)

      targets = Functions.nodes(value, node, step.rule.ampersand(node))
      list = node.node_type.items.has_key?(field)
      return errors << TooManyNodesError.new(value.position, step.name, node_type, targets) if !list && targets.size > 1

      if wrong = targets.find { |target| target.node_type.keyword != node_type }
        return errors << WrongNodeTypeError.new(value.position, step.name, node_type, wrong)
      end

      targets = node.referenced(field) | targets if list
      ids = Domain::Node.ref_ids(targets)
      given = list ? JSON::Any.new(ids) : (ids.first? || JSON::Any.new(nil))
      edit = RefEdit.new(targets, given, Trace::EDITED, node.json[field]? == given, given.to_json)

      write(step, node, field, edit, state.trace)
    end

    # `remove(select(...))` on a list of refs; the nodes stay where they are.
    private def self.remove(step : Step, node : Domain::Node, field : String, trace : Trace) : Nil
      held = node.referenced(field)
      kept = held - Functions::Remove.new.nodes(step.declaration.value, node, step.rule.ampersand(node))
      given = JSON::Any.new(Domain::Node.ref_ids(kept))

      write(step, node, field, RefEdit.new(kept, given, Output::Explainer::REMOVED, kept.size == held.size), trace)
    end

    # The nodes a ref takes, `given` their ref IDs, recorded as `verb`,
    # `shown` the value inspect shows.
    record RefEdit, targets : Array(Domain::Node), given : JSON::Any, verb : String, unchanged : Bool,
      shown : String? = nil

    private def self.write(step : Step, node : Domain::Node, field : String, edit : RefEdit, trace : Trace) : Nil
      trace.start_field(node, step.name)
      return trace.record(node, step, edit.verb, edit.shown, unchanged: true) if edit.unchanged

      node.edit_field(step.name, edit.given)
      node.link(field, edit.targets)
      trace.record(node, step, edit.verb, edit.shown)
    end
  end
end
