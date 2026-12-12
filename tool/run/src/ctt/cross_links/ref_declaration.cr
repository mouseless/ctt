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
      pointing = attribute.pointing.not_nil!
      node_type = pointing.keyword
      value = compiled
      context = state.placed_context(self, node)
      reordering = value.list.as?(Functions::ReorderingFunction)
      return reorder(node, attribute, reordering, context, state) if reordering
      return remove(node, attribute, context, state) if value.list

      result = value.evaluate(context)
      result.error.try { |error| return errors << error }
      ref(result, value, node_type).try { |error| return errors << error }

      targets = result.nodes
      list = !attribute.collection.single?
      return errors << TooManyNodesError.new(value.position, name, node_type, targets) if !list && targets.size > 1

      if wrong = targets.find { |target| !pointing.holds?(target.node_type.name) }
        return errors << WrongNodeTypeError.new(value.position, name, node_type, wrong)
      end

      targets = node.referenced(attribute_key) | targets if list
      ids = Trees::Refs.new(targets).ids
      given = list ? Trees::Value.new(ids) : (ids.first? || Trees::NONE)
      edit = RefEdit.new(targets, given, Transforming::Action::Edit, node[attribute_key]? == given, given.to_json)

      write(node, attribute, edit, state)
    end

    private def reorder(
      node : Trees::Node,
      attribute : Attributes::Attribute,
      reordering : Functions::ReorderingFunction,
      context : Functions::Context,
      state : Transforming::RunState,
    ) : Nil
      held = node.referenced(attribute.key)
      sorted = reordering.reordered(held, compiled, context)
      return state.errors << sorted if sorted.is_a?(Error)

      given = Trees::Value.new(Trees::Refs.new(sorted).ids)
      edit = RefEdit.new(sorted, given, Transforming::Action::Edit, sorted == held)
      write(node, attribute, edit, state)
    end

    private def remove(
      node : Trees::Node,
      attribute : Attributes::Attribute,
      context : Functions::Context,
      state : Transforming::RunState,
    ) : Nil
      held = node.referenced(attribute.key)
      kept = held - compiled.evaluate(context).nodes
      kept.reject! { |target| Functions::Remove.names?(compiled, target) }
      given = Trees::Value.new(Trees::Refs.new(kept).ids)

      edit = RefEdit.new(kept, given, Transforming::Action::Remove, kept.size == held.size)
      write(node, attribute, edit, state)
    end

    private def write(
      node : Trees::Node,
      attribute : Attributes::Attribute,
      edit : RefEdit,
      state : Transforming::RunState,
    ) : Nil
      history = state.history
      history.start_attribute(node, name)
      return history.record(node, self, edit.action, edit.shown, unchanged: true) if edit.unchanged

      relation = RelationWrite.new(node, attribute, self, state) if attribute.relation
      edit.given.none? ? node.edit_attribute(name, edit.given) : node.link(attribute.key, edit.targets)
      history.record(node, self, edit.action, edit.shown)
      relation.try(&.execute)
    end

    private def ref(result : Functions::Result, call : Declarations::Value, pointed : String) : Error?
      given = result.value || return nil
      found = given.as_a?.try(&.first?) || (given if Attributes::DataType.of(given)) || return nil

      Attributes::TypeMismatchError.new(call.position, name, [pointed], Attributes::DataType.shown(found))
    end
  end
end
