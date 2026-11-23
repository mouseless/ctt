module Ctt::Transforming
  module Refs
    TYPE = "ref"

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
      checking = Functions::Checking.new(node_type, selectors)
      if function = Functions.checked_list(value)
        return function.check(declaration, node_type.items.has_key?(field) ? [pointed] : nil, checking, nodes: true)
      end

      if value.kind.call?
        Functions.check(value, checking)
        given = Functions.given(value, checking) || return

        return Takes.check_ref(declaration, value, given, pointed)
      end

      raise TypeMismatchError.new(value.position, declaration.property, [pointed], ValueChecker.describe(value))
    end

    def self.run(step : Step, node : Domain::Node, state : RunState) : Nil
      errors = state.errors
      field = node.node_type.field(step.name) || return
      node_type = Domain::Naming.kebab(node.node_type.references[field])
      value = step.declaration.value
      context = state.context(node, step.rule.ampersand(node)).copy_with(place: step.declaration.place.try(&.attribute))
      return remove(step, node, field, context, state.trace) if Functions.list(value)

      result = Functions.evaluate(value, context)
      result.error.try { |error| return errors << error }
      Takes.ref(result, value, step.name, node_type).try { |error| return errors << error }

      targets = result.nodes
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

    private def self.remove(
      step : Step,
      node : Domain::Node,
      field : String,
      context : Functions::Context,
      trace : Trace,
    ) : Nil
      held = node.referenced(field)
      kept = held - Functions.evaluate(step.declaration.value, context).nodes
      given = JSON::Any.new(Domain::Node.ref_ids(kept))

      write(step, node, field, RefEdit.new(kept, given, Output::Explainer::VERB_REMOVED, kept.size == held.size), trace)
    end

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
