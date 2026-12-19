module Ctt::Declarations
  abstract struct AttributeDeclaration
    EMPTIED = "[]"

    def run(node : Trees::Node, state : Transforming::RunState) : Nil
      attribute = node.node_type.attribute_named(name) || return
      return unless own_slot?(node, attribute)
      return if attribute_type.try(&.data_type?) && attribute.attribute_type.node_type?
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
      each_kept(attachments, place_at(node, state)) do |attachment, index|
        state.requests.filled(node, attribute_key, index + 1)
        yield attachment, index
      end
    end

    private def asked_value(
      attribute : Attributes::Attribute,
      attachment : Trees::Attachment,
      default : Trees::Value?,
    ) : Trees::Value?
      attachment.value_for(attribute).try { |value| return value }

      key = attachment.entry_key
      default.try { |given| given.as_a?.try(&.first?) || given.as_h?.try(&.[key]?) }
    end

    private def attached_value(
      value : Value,
      key : String,
      attribute : Attributes::Attribute,
      context : Functions::Context,
      state : Transforming::RunState,
    ) : {String, Trees::Value}?
      errors = state.errors
      result = value.evaluate(context)
      result.error.try { |failure| return failed(errors, failure) }

      given = result.value
      if result.entry.nil? && !given.try(&.json?)
        return failed(errors, attached_list(attribute)) if given.try { |held| held.as_a? || held.as_h? }
        if attribute.collection.hash? && given
          shown = Attributes::DataType.shown(given)
          return failed(errors, Collections::EntriesExpectedError.new(value.position, name, shown))
        end
      end

      pair = result.entry.try { |found| found unless found[1].none? } || {key, given || return nil}
      return emptied(pair[0], value, attribute, errors) if value.kind.entry? && value.args.last.kind.empty?
      attribute.mismatch(pair[1], value.position, syntax).try { |mismatch| return failed(errors, mismatch) }

      pair
    end

    private def emptied(
      key : String,
      value : Value,
      attribute : Attributes::Attribute,
      errors : Array(Error),
    ) : {String, Trees::Value}?
      type = attribute.data_type || return nil
      empty = type.empty || return failed(errors, Attributes::NoEmptyValueError.new(value.position, name, type.shown))

      {key, empty}
    end

    private def attached_list(attribute : Attributes::Attribute) : Attributes::AttachedListError
      Attributes::AttachedListError.new(syntax.value.position, name, attribute.collection_name)
    end

    private def failed(errors : Array(Error), error : Error) : Nil
      errors << error

      nil
    end

    private def each_kept(
      attachments : Array(Trees::Attachment),
      place : Syntax::ContentPlace?,
      & : Trees::Attachment, Int32 ->
    ) : Nil
      picked = place.try(&.picked(attachments))
      attachments.each_with_index do |attachment, index|
        yield attachment, index if picked.nil? || picked.includes?(index)
      end
    end
  end
end
