module Ctt::CrossLinks
  struct RefDeclaration
    record RefEdit,
      targets : Array(Trees::Node),
      given : Trees::Value,
      action : Transforming::Action,
      unchanged : Bool,
      shown : String? = nil

    def run(node : Trees::Node, attribute : Attributes::Attribute, state : Transforming::RunState) : Nil
      errors = state.errors
      attribute_key = attribute.key
      node_type = attribute.node_type.not_nil!.naming.kebab
      value = compiled
      context = state.placed_context(self, node)
      reordering = value.list.as?(Functions::ReorderingFunction)
      return reorder(node, attribute_key, reordering, context, state) if reordering
      return remove(node, attribute_key, context, state.history) if value.list

      result = value.evaluate(context)
      result.error.try { |error| return errors << error }
      ref(result, value, node_type).try { |error| return errors << error }

      targets = result.nodes
      list = !attribute.collection.single?
      return errors << TooManyNodesError.new(value.position, name, node_type, targets) if !list && targets.size > 1

      if wrong = targets.find { |target| target.node_type.keyword != node_type }
        return errors << WrongNodeTypeError.new(value.position, name, node_type, wrong)
      end

      targets = node.referenced(attribute_key) | targets if list
      ids = Links.ref_ids(targets)
      given = list ? Trees::Value.new(ids) : (ids.first? || Trees::NONE)
      edit = RefEdit.new(targets, given, Transforming::Action::Edit, node[attribute_key]? == given, given.to_json)

      write(node, attribute_key, edit, state.history)
    end

    private def reorder(
      node : Trees::Node,
      attribute_key : String,
      reordering : Functions::ReorderingFunction,
      context : Functions::Context,
      state : Transforming::RunState,
    ) : Nil
      held = node.referenced(attribute_key)
      sorted = reordering.reordered(held, compiled, context)
      return state.errors << sorted if sorted.is_a?(Error)

      edit = RefEdit.new(sorted, Trees::Value.new(Links.ref_ids(sorted)), Transforming::Action::Edit, sorted == held)
      write(node, attribute_key, edit, state.history)
    end

    private def remove(
      node : Trees::Node,
      attribute_key : String,
      context : Functions::Context,
      history : Transforming::History,
    ) : Nil
      held = node.referenced(attribute_key)
      kept = held - compiled.evaluate(context).nodes
      kept.reject! { |target| Functions::Remove.names?(compiled, target) }
      given = Trees::Value.new(Links.ref_ids(kept))

      edit = RefEdit.new(kept, given, Transforming::Action::Remove, kept.size == held.size)
      write(node, attribute_key, edit, history)
    end

    private def write(node : Trees::Node, attribute_key : String, edit : RefEdit, history : Transforming::History) : Nil
      history.start_attribute(node, name)
      return history.record(node, self, edit.action, edit.shown, unchanged: true) if edit.unchanged

      edit.given.none? ? node.edit_attribute(name, edit.given) : node.link(attribute_key, edit.targets)
      history.record(node, self, edit.action, edit.shown)
    end

    private def ref(result : Functions::Result, call : Declarations::Value, pointed : String) : Error?
      found = result.value.try(&.as_a?).try(&.first?) || return nil

      Attributes::TypeMismatchError.new(call.position, name, [pointed], Attributes::DataType.shown(found))
    end
  end
end
