module Ctt::Rules
  struct MapStep
    def run(node : Trees::Node, attribute : Attributes::Attribute, state : Transforming::RunState) : Nil
      value = compiled
      return node.attach(attribute.key, [] of Trees::Attachment, replace: true) if value.kind.empty?
      if value.kind.null?
        state.requests.withdraw_mapped(node, attribute.key)

        return node.detach(attribute.key)
      end
      if value.auto?
        return unless attribute.collection.single?

        return state.requests.ask_mapped(node, attribute.key, declaration.position)
      end

      context = state.context(self, node)
      return remove(node, attribute, value, context, state) if value.list.is_a?(Functions::Remove)

      attachments = attachments(value, context, state) || return
      if attribute.collection.single? && attachments.size > 1
        nodes = attachments.map(&.anchor)
        keyword = nodes.first.node_type.keyword

        return state.errors << CrossLinks::TooManyNodesError.new(value.position, name, keyword, nodes)
      end

      node.attach(attribute.key, attachments, replace: attribute.collection.single?)
      attachments.each do |attachment|
        state.history.record(node, self, Transforming::Action::Add, attached: attachment)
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
      gone = value.args.flat_map { |argument| argument.evaluate(context).nodes }.to_set
      held = node.attachments(attribute.key) || [] of Trees::Attachment
      taken = held.select { |attachment| attachment.attribute.nil? && gone.includes?(attachment.anchor) }
      node.attach(attribute.key, held - taken, replace: true)
      dropped = node.items(attribute.key).select { |item| item.attachment.try { |on| taken.includes?(on) } }
      state.tree.remove(dropped)
      taken.each { |attachment| state.history.record(node, self, Transforming::Action::Remove, attached: attachment) }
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

    private def fill(node : Trees::Node, attribute : Attributes::Attribute, state : Transforming::RunState) : Nil
      types = attribute.data_type_names
      given = (node.attachments(attribute.key) || [] of Trees::Attachment).compact_map(&.value)
      taken = given.select { |value| Attributes::DataType.takes?(types, value) }
      given.each_with_index(1) do |value, place|
        state.requests.leave_unfilled(node, attribute.key, place, declaration.position) unless taken.includes?(value)
      end

      node.write_attribute(attribute.key, JSON::Any.new(taken))
    end
  end
end
