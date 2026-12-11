module Ctt::Declarations
  abstract struct AttributeDeclaration
    EMPTIED = "[]"

    def run(node : Trees::Node, state : Transforming::RunState) : Nil
      attribute = node.node_type.attribute_named(name) || return
      return unless own_slot?(node, attribute)
      return keep(node, state) if default? && given?(node, attribute)

      run(node, attribute, state)
    end

    def given?(node : Trees::Node, attribute : Attributes::Attribute) : Bool
      node.has_attribute?(name) || !node.slot(attribute.key).nil?
    end

    private def own_slot?(node : Trees::Node, attribute : Attributes::Attribute) : Bool
      held = slot || return true

      attribute.union.try(&.kind.holds_slot?(node, attribute, held)) != false
    end

    abstract def run(node : Trees::Node, attribute : Attributes::Attribute, state : Transforming::RunState) : Nil

    private def given_attachments(
      node : Trees::Node,
      attribute_key : String,
      state : Transforming::RunState,
    ) : Array(Trees::Attachment)?
      return nil unless state.read_root

      attachments = node.attachments(attribute_key) || return nil

      attachments unless attachments.empty?
    end

    private def clear_held(
      node : Trees::Node, attribute : Attributes::Attribute, emptied : Bool,
      state : Transforming::RunState,
    ) : Nil
      key = attribute.key
      unless emptied
        state.requests.withdraw(node, key)
        state.requests.fill_again(node, key)
      end
      held = node.values[key]?.as?(Trees::Items)
      unchanged = emptied ? held.try(&.empty?) == true : held.nil?
      state.history.start_attribute(node, name)
      unless unchanged
        node[key]?.try { |was| state.earlier.keep(node, key) { was } }
        taken = node.items(key)
        CrossLinks::Roles.new(node, self, state).release(taken) { state.tree.remove(taken) } unless taken.empty?
        node.restart_numbers(key)
        node.delete(key)
        node.hold_items(key) if emptied
      end

      action = emptied && !attribute.attribute_type.mark? ? Transforming::Action::Edit : Transforming::Action::Remove
      state.history.record(node, self, action, emptied ? EMPTIED : "null", unchanged: unchanged)
    end

    private def each_answered(
      node : Trees::Node,
      attribute_key : String,
      attachments : Array(Trees::Attachment),
      state : Transforming::RunState,
      & : Trees::Attachment, Int32 ->
    ) : Nil
      each_kept(attachments) do |attachment, index|
        state.requests.filled(node, attribute_key, index + 1)
        yield attachment, index
      end
    end

    private def each_kept(attachments : Array(Trees::Attachment), & : Trees::Attachment, Int32 ->) : Nil
      picked = syntax.place.try(&.picked(attachments))
      attachments.each_with_index do |attachment, index|
        yield attachment, index if picked.nil? || picked.includes?(index)
      end
    end
  end
end
