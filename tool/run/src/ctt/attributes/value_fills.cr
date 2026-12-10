module Ctt::Attributes
  struct ValueDeclaration
    private def attached_list(attribute : Attribute) : AttachedListError
      AttachedListError.new(syntax.value.position, name, attribute.collection.hash? ? "hash" : "list")
    end

    private def listing_attached?(node : Trees::Node, attribute : Attribute, state : Transforming::RunState) : Bool
      return false unless state.read_root && attribute.attaches_values?
      return false if node.attachments(attribute.key).try(&.empty?) != false

      !function.nil? || syntax.values.size > 1
    end

    private def attached(
      node : Trees::Node,
      attribute : Attribute,
      state : Transforming::RunState,
    ) : Array(Trees::Attachment)?
      return nil unless state.read_root && attribute.attaches_values? && function.nil?

      value = compiled
      return nil if value.auto?
      return nil if (value.kind.empty? || value.kind.none?) && syntax.place.try(&.kept).nil?

      attachments = node.attachments(attribute.key) || return nil
      attachments unless attachments.empty?
    end

    private def fill(
      node : Trees::Node,
      attribute : Attribute,
      attachments : Array(Trees::Attachment),
      state : Transforming::RunState,
    ) : Nil
      context = state.context(self, node)
      place = syntax.place
      fills = node.fills(attribute.key)
      attachments.each_with_index do |attachment, index|
        next unless place.nil? || place.keeps?(attachments, index)
        next if default? && node.rule_filled?(attribute.key, attachment)

        key = attachment.held_key || attachment.anchor.id.text
        state.requests.filled(node, attribute.key, index + 1)
        next fills.delete(attachment) if compiled.kind.none?
        if compiled.kind.empty?
          empty = attribute.data_type.try(&.empty) || return state.errors << no_empty(attribute)
          node.rule_filled(attribute.key, attachment)
          next fills[attachment] = {key, empty}
        end

        reading = context.copy_with(
          node: attachment.anchor,
          entry: attachment.entry,
          held: attachment.value,
          place: nil,
        )
        pair = attached_value(key, attribute, reading, state)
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

    private def asked(
      node : Trees::Node,
      attribute : Attribute,
      state : Transforming::RunState,
    ) : Array(Trees::Attachment)?
      return nil unless state.read_root && attribute.attaches_values? && compiled.auto? && function.nil?

      attachments = node.attachments(attribute.key) || return nil
      attachments unless attachments.empty?
    end

    private def fill_asked(
      node : Trees::Node,
      attribute : Attribute,
      attachments : Array(Trees::Attachment),
      state : Transforming::RunState,
    ) : Nil
      types = attribute.data_types
      place = syntax.place
      fills = node.fills(attribute.key)
      default = attribute.default.try(&.clone)
      attachments.each_with_index do |attachment, index|
        next unless place.nil? || place.keeps?(attachments, index)
        next if fills.has_key?(attachment)

        value = attachment.value
        key = attachment.key || value.try(&.as_s?) || attachment.anchor.id.text
        next fills[attachment] = {key, value} if value && DataType.takes?(types, value)

        fallback = default.try { |given| given.as_a?.try(&.first?) || given.as_h?.try(&.[key]?) }
        next fills[attachment] = {key, fallback} if fallback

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
      given = Trees::Value.new(attribute.collection.hash? ? filled.to_h : filled.map(&.[1]))
      state.history.start_attribute(node, name)
      node.edit_attribute(name, given)
      state.history.record(node, self, Transforming::Action::Edit, given)
    end

    private def no_empty(attribute : Attribute) : NoEmptyValueError
      NoEmptyValueError.new(syntax.value.position, syntax.property, attribute.data_type.try(&.shown) || "")
    end

    private def attached_value(
      key : String,
      attribute : Attribute,
      context : Functions::Context,
      state : Transforming::RunState,
    ) : {String, Trees::Value}?
      value = compiled
      errors = state.errors
      result = value.evaluate(context)
      result.error.try { |failure| return failed(errors, failure) }

      given = result.value
      if result.entry.nil? && !given.try(&.json?)
        return failed(errors, attached_list(attribute)) if given.try { |held| held.as_a? || held.as_h? }
        if attribute.collection.hash? && given
          return failed(errors, Collections::EntriesExpectedError.new(value.position, name, DataType.shown(given)))
        end
      end

      pair = result.entry.try { |found| found unless found[1].none? } || {key, given || return nil}
      attribute.mismatch(pair[1], value.position, syntax).try { |mismatch| return failed(errors, mismatch) }

      pair
    end
  end
end
