module Ctt::Attributes
  struct ValueDeclaration
    private def clears? : Bool
      value = compiled

      (value.kind.empty? || value.kind.none?) && syntax.place.try(&.kept).nil?
    end

    private def fill(
      node : Trees::Node,
      attribute : Attribute,
      attachments : Array(Trees::Attachment),
      state : Transforming::RunState,
    ) : Nil
      context = state.context(self, node)
      fills = node.fills(attribute.key)
      each_answered(node, attribute.key, attachments, state) do |attachment|
        next if default? && node.rule_filled?(attribute.key, attachment)

        key = attachment.entry_key
        next fills.delete(attachment) if compiled.kind.none?
        if compiled.kind.empty?
          empty = empty_item(attribute)
          return state.errors << empty if empty.is_a?(Error)

          node.rule_filled(attribute.key, attachment)
          next fills[attachment] = {key, empty}
        end

        reading = context.copy_with(
          node: attachment.anchor,
          entry: attachment.entry,
          held: attachment.value,
          place: nil,
        )
        pair = attached_value(compiled, key, attribute, reading, state)
        node.rule_filled(attribute.key, attachment) if pair
        next fills[attachment] = pair if pair

        fills.delete(attachment)
      end
      write_fills(node, attribute, attachments, fills, state)
    end

    private def mapped_empty?(node : Trees::Node, attribute : Attribute, state : Transforming::RunState) : Bool
      return false unless state.read_root && attribute.attaches_values? && syntax.place

      node.attachments(attribute.key).try(&.empty?) || false
    end

    private def fill_asked(
      node : Trees::Node,
      attribute : Attribute,
      attachments : Array(Trees::Attachment),
      state : Transforming::RunState,
    ) : Nil
      fills = node.fills(attribute.key)
      default = attribute.default.try(&.clone)
      each_kept(attachments, place_at(node, state)) do |attachment, index|
        next if fills.has_key?(attachment)

        asked = asked_value(attribute, attachment, default)
        next fills[attachment] = {attachment.entry_key, asked} if asked

        state.requests.leave_unfilled(node, attribute.key, index + 1, syntax.value.position)
      end
      write_fills(node, attribute, attachments, fills, state)
    end

    private def write_fills(
      node : Trees::Node,
      attribute : Attribute,
      attachments : Array(Trees::Attachment),
      fills : Hash(Trees::Attachment, {String, Trees::Value}),
      state : Transforming::RunState,
    ) : Nil
      filled = attachments.compact_map { |attachment| fills[attachment]? }
      given = attribute.packed(node.loaded_entries(attribute.key) + filled)
      state.history.start_attribute(node, name)
      node.edit_attribute(name, given)
      state.history.record(node, self, Transforming::Action::Edit, given)
    end

    private def empty_item(attribute : Attribute) : Trees::Value | NoEmptyValueError
      attribute.data_type.try(&.empty) ||
        NoEmptyValueError.new(syntax.value.position, syntax.property, attribute.data_type.try(&.shown) || "")
    end
  end
end
