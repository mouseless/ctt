require "../declarations/attribute_step"

module Ctt::CrossLinks
  struct RefStep < Declarations::AttributeStep
    TYPE = "ref"

    record RefEdit,
      targets : Array(Trees::Node),
      given : JSON::Any,
      action : Transforming::Action,
      unchanged : Bool,
      shown : String? = nil

    def run(node : Trees::Node, attribute : Attributes::Attribute, state : Transforming::RunState) : Nil
      errors = state.errors
      attribute_key = attribute.key
      node_type = attribute.node_type.not_nil!.naming.kebab
      value = declaration.value
      context = state.placed_context(self, node)
      return remove(node, attribute_key, context, state.history) if Functions.list(value)

      result = Functions.evaluate(value, context)
      result.error.try { |error| return errors << error }
      ref(result, value, node_type).try { |error| return errors << error }

      targets = result.nodes
      list = !attribute.collection.single?
      return errors << TooManyNodesError.new(value.position, name, node_type, targets) if !list && targets.size > 1

      if wrong = targets.find { |target| target.node_type.keyword != node_type }
        return errors << WrongNodeTypeError.new(value.position, name, node_type, wrong)
      end

      targets = node.referenced(attribute_key) | targets if list
      ids = Trees::Node.ref_ids(targets)
      given = list ? JSON::Any.new(ids) : (ids.first? || JSON::Any.new(nil))
      edit = RefEdit.new(targets, given, Transforming::Action::Edit, node.json[attribute_key]? == given, given.to_json)

      write(node, attribute_key, edit, state.history)
    end

    private def remove(
      node : Trees::Node,
      attribute_key : String,
      context : Functions::Context,
      history : Transforming::History,
    ) : Nil
      held = node.referenced(attribute_key)
      kept = held - Functions.evaluate(declaration.value, context).nodes
      given = JSON::Any.new(Trees::Node.ref_ids(kept))

      edit = RefEdit.new(kept, given, Transforming::Action::Remove, kept.size == held.size)
      write(node, attribute_key, edit, history)
    end

    private def write(node : Trees::Node, attribute_key : String, edit : RefEdit, history : Transforming::History) : Nil
      history.start_attribute(node, name)
      return history.record(node, self, edit.action, edit.shown, unchanged: true) if edit.unchanged

      node.edit_attribute(name, edit.given)
      node.link(attribute_key, edit.targets)
      history.record(node, self, edit.action, edit.shown)
    end

    private def ref(result : Functions::Result, call : Syntax::Value, pointed : String) : Error?
      found = result.value.try(&.as_a?).try(&.first?) || return nil

      Attributes::TypeMismatchError.new(call.position, name, [pointed], Attributes::DataType.shown(found))
    end
  end
end
