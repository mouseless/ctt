module Ctt::Rules
  struct MapStep
    def run(node : Trees::Node, attribute : Attributes::Attribute, state : Transforming::RunState) : Nil
      value = compiled
      if value.kind.empty?
        node.attach(attribute.key, [] of Trees::Attachment, replace: true)
        fill(node, attribute, state) if attribute.holds_values?

        return record_mapped(state, node, Transforming::Action::Edit)
      end
      if value.kind.null?
        state.requests.withdraw_mapped(node, attribute.key)
        node.detach(attribute.key)
        clear_values(node, attribute, state) if attribute.holds_values?

        return record_mapped(state, node, Transforming::Action::Remove)
      end
      if value.auto?
        record_mapped(state, node, Transforming::Action::Add)
        return state.requests.ask_mapped(node, attribute.key, declaration.position) if attribute.collection.single?
        auto_values(node, attribute) if attribute.holds_values?

        return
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
      if attachments.empty?
        found_none(node, attribute)
        record_mapped(state, node, Transforming::Action::Add, unchanged: true)
      end

      attachments.each do |attachment|
        record_mapped(state, node, Transforming::Action::Add, attached: attachment)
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
      held = attached(node, attribute)
      taken = held.select { |attachment| gone?(attachment, gone, gone_values) }
      kept = held - taken
      node.attach(attribute.key, kept, replace: true)
      dropped = node.items(attribute.key).select { |item| item.attachment.try { |on| taken.includes?(on) } }
      state.tree.remove(dropped)
      found_none(node, attribute) if kept.empty? && !taken.empty?
      taken.each { |attachment| record_mapped(state, node, Transforming::Action::Remove, attached: attachment) }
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

    private def attached(node : Trees::Node, attribute : Attributes::Attribute) : Array(Trees::Attachment)
      node.attachments(attribute.key) || [] of Trees::Attachment
    end

    private def record_mapped(
      state : Transforming::RunState, node : Trees::Node, action : Transforming::Action,
      unchanged : Bool = false,
      attached : Trees::Attachment? = nil,
    ) : Nil
      state.history.record(node, self, action, unchanged: unchanged, attached: attached, mapped: true)
    end

    private def clear_values(node : Trees::Node, attribute : Attributes::Attribute, state : Transforming::RunState) : Nil
      state.requests.fill_again(node, attribute.key)
      node.fills(attribute.key).clear
      node.write_attribute(attribute.key, nil)
    end

    private def auto_values(node : Trees::Node, attribute : Attributes::Attribute) : Nil
      return if node.attachments(attribute.key).try(&.any?) || node.json.has_key?(attribute.key)

      default = attribute.default.try { |given| JSON.parse(given.to_json) }
      node.write_attribute(attribute.key, default || attribute.empty_value(declaration))
    end

    private def found_none(node : Trees::Node, attribute : Attributes::Attribute) : Nil
      collection = attribute.collection
      return if collection.single? || node.json.has_key?(attribute.key)

      empty = collection.hash? ? JSON::Any.new({} of String => JSON::Any) : JSON::Any.new([] of JSON::Any)
      node.write_attribute(attribute.key, empty)
    end

    private def fill(node : Trees::Node, attribute : Attributes::Attribute, state : Transforming::RunState) : Nil
      types = attribute.data_type_names
      fills = node.fills(attribute.key)
      fills.clear
      state.requests.fill_again(node, attribute.key)
      state.requests.filled_by(node, attribute.key, declaration.position)
      attached(node, attribute).each_with_index(1) do |attachment, place|
        value = attachment.value
        next fills[attachment] = {attachment.key || value.as_s? || value.to_json, value} if value && Attributes::DataType.takes?(types, value)

        state.requests.leave_unfilled(node, attribute.key, place, declaration.position)
      end

      pairs = fills.values
      return node.write_attribute(attribute.key, JSON::Any.new(pairs.map(&.[1]))) unless attribute.collection.hash?

      node.write_attribute(attribute.key, JSON::Any.new(pairs.to_h))
    end
  end
end
