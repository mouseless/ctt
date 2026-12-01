module Ctt::Rules
  struct MapStep
    def run(node : Trees::Node, attribute : Attributes::Attribute, state : Transforming::RunState) : Nil
      value = compiled
      if value.kind.empty?
        node.attach(attribute.key, [] of Trees::Attachment, replace: true)

        return state.history.record(node, self, Transforming::Action::Edit, mapped: true)
      end
      if value.kind.null?
        state.requests.withdraw_mapped(node, attribute.key)
        node.detach(attribute.key)

        return state.history.record(node, self, Transforming::Action::Remove, mapped: true)
      end
      if value.auto?
        state.history.record(node, self, Transforming::Action::Add, mapped: true)
        return unless attribute.collection.single?

        return state.requests.ask_mapped(node, attribute.key, declaration.position)
      end

      context = state.context(self, node)
      return remove(node, attribute, value, context, state) if value.list.is_a?(Functions::Remove)

      attachments = attachments(value, context, state) || return
      if attribute.collection.single? && attachments.size > 1
        if attachments.any?(&.attribute)
          return state.errors << Attributes::TooManyValuesError.new(value.position, name, attachments.size, node)
        end

        nodes = attachments.map(&.anchor)
        keyword = nodes.first.node_type.keyword

        return state.errors << CrossLinks::TooManyNodesError.new(value.position, name, keyword, nodes)
      end

      node.attach(attribute.key, attachments, replace: attribute.collection.single?)
      found_none(node, attribute) if attachments.empty?
      state.history.record(node, self, Transforming::Action::Add, unchanged: true, mapped: true) if attachments.empty?
      attachments.each do |attachment|
        state.history.record(node, self, Transforming::Action::Add, attached: attachment, mapped: true)
      end
      fill(node, attribute, state) if attribute.holds_values?
    end

    private def remove(
      node : Trees::Node,
      attribute : Attributes::Attribute,
      value : Declarations::Value,
      context : Functions::Context,
      state : Transforming::RunState,
    ) : Nil
      gone = value.args.flat_map { |argument| attachments(argument, context, state) || [] of Trees::Attachment }.to_set
      gone_values = gone.compact_map(&.value).to_set
      held = node.attachments(attribute.key) || [] of Trees::Attachment
      taken = held.select { |attachment| gone?(attachment, gone, gone_values) }
      node.attach(attribute.key, held - taken, replace: true)
      dropped = node.items(attribute.key).select { |item| item.attachment.try { |on| taken.includes?(on) } }
      state.tree.remove(dropped)
      taken.each { |attachment| state.history.record(node, self, Transforming::Action::Remove, attached: attachment, mapped: true) }
      fill(node, attribute, state) if attribute.holds_values?
    end

    private def gone?(
      attachment : Trees::Attachment,
      gone : Set(Trees::Attachment),
      gone_values : Set(JSON::Any),
    ) : Bool
      return true if gone.includes?(attachment)

      attachment.value.try { |held| gone_values.includes?(held) } || false
    end

    private def attachments(
      value : Declarations::Value,
      context : Functions::Context,
      state : Transforming::RunState,
    ) : Array(Trees::Attachment)?
      function = value.reading
      return function.attachments(value, context) if function.is_a?(Functions::Select)

      found = value.evaluate(context)
      if error = found.error
        state.errors << error

        return nil
      end

      found.nodes.map { |source| Trees::Attachment.new(source) }
    end

    private def found_none(node : Trees::Node, attribute : Attributes::Attribute) : Nil
      collection = attribute.collection
      return if collection.single? || node.json.has_key?(attribute.key)

      empty = collection.hash? ? JSON::Any.new({} of String => JSON::Any) : JSON::Any.new([] of JSON::Any)
      node.write_attribute(attribute.key, empty)
    end

    private def fill(node : Trees::Node, attribute : Attributes::Attribute, state : Transforming::RunState) : Nil
      types = attribute.data_type_names
      taken = [] of {Trees::Attachment, JSON::Any}
      state.requests.fill_again(node, attribute.key)
      state.requests.filled_by(node, attribute.key, declaration.position)
      (node.attachments(attribute.key) || [] of Trees::Attachment).each_with_index(1) do |attachment, place|
        value = attachment.value
        next taken << {attachment, value} if value && Attributes::DataType.takes?(types, value)

        state.requests.leave_unfilled(node, attribute.key, place, declaration.position)
      end

      values = taken.map(&.[1])
      return node.write_attribute(attribute.key, JSON::Any.new(values)) unless attribute.collection.hash?

      keyed = taken.to_h { |attachment, value| {attachment.key || value.as_s? || value.to_json, value} }
      node.write_attribute(attribute.key, JSON::Any.new(keyed))
    end
  end
end
