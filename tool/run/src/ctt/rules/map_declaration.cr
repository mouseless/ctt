module Ctt::Rules
  struct MapDeclaration
    def rule_kind(tree_name : Trees::TreeName) : String
      Transforming::Result::RULE_KIND_MAP
    end

    def on_loaded?(node : Trees::Node, read_root : Trees::Node?) : Bool
      false
    end

    def maps? : Bool
      true
    end

    def given?(node : Trees::Node, attribute : Attributes::Attribute) : Bool
      node.attachments(attribute.key).try { |attachments| !attachments.empty? } || false
    end

    def kept_action : Transforming::Action
      Transforming::Action::Add
    end

    def run(node : Trees::Node, attribute : Attributes::Attribute, state : Transforming::RunState) : Nil
      value = compiled
      if value.kind.empty?
        node.attach(attribute.key, [] of Trees::Attachment, replace: true)
        fill(node, attribute, state) if attribute.attaches_values?
        hold_empty(node, attribute)

        return record_mapped(state, node, Transforming::Action::Edit)
      end
      return drop_picked(node, attribute, place_at(node, state).not_nil!, state) if syntax.drops_picked?

      if value.kind.none?
        state.requests.withdraw_mapped(node, attribute.key)
        node.detach(attribute.key)
        clear_values(node, attribute, state) if attribute.attaches_values?
        drop_waiting(node, attribute)

        return record_mapped(state, node, Transforming::Action::Remove)
      end

      if value.auto?
        record_mapped(state, node, Transforming::Action::Add)
        shape = attribute.shape || return ask_mapped(node, attribute, state)
        shape.map_auto { return ask_mapped(node, attribute, state) }
        auto_values(node, attribute) if attribute.attaches_values?

        return
      end

      context = state.context(self, node)
      return remove(node, attribute, value, context, state) if value.list.is_a?(Functions::Remove)

      reordering = value.list.as?(Functions::ReorderingFunction)
      return reorder(node, attribute, reordering, value, context, state) if reordering

      attachments = values.flat_map { |each| attachments(each, context, state) || return }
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
      fill(node, attribute, state) if attribute.attaches_values?
      hold_waiting(node, attribute)
    end

    private def drop_picked(
      node : Trees::Node,
      attribute : Attributes::Attribute,
      place : Syntax::ContentPlace,
      state : Transforming::RunState,
    ) : Nil
      attachments = node.attachments(attribute.key) || [] of Trees::Attachment
      picked = place.picked(attachments)
      left = attachments.each_with_index.reject { |_, at| picked.includes?(at) }.map(&.[0]).to_a
      unchanged = left.size == attachments.size
      node.attach(attribute.key, left, replace: true) unless unchanged
      fill(node, attribute, state) if attribute.attaches_values?
      record_mapped(state, node, Transforming::Action::Remove, unchanged: unchanged)
    end

    private def remove(
      node : Trees::Node,
      attribute : Attributes::Attribute,
      value : Declarations::Value,
      context : Functions::Context,
      state : Transforming::RunState,
    ) : Nil
      return unless node.attachments(attribute.key)

      gone = value.args.flat_map { |argument| attachments(argument, context, state) || [] of Trees::Attachment }.to_set
      gone_values = gone.compact_map(&.value).to_set
      held = attached(node, attribute)
      taken = held.select { |attachment| gone?(attachment, gone, gone_values) || named?(value, attachment) }
      kept = held - taken
      node.attach(attribute.key, kept, replace: true)
      dropped = node.items(attribute.key).select { |item| item.attachment.try { |on| taken.includes?(on) } }
      state.tree.remove(dropped)
      found_none(node, attribute) if kept.empty? && !taken.empty?
      taken.each { |attachment| record_mapped(state, node, Transforming::Action::Remove, attached: attachment) }
      fill(node, attribute, state) if attribute.attaches_values?
    end

    private def named?(call : Declarations::Value, attachment : Trees::Attachment) : Bool
      attachment.key.try { |key| return Functions::Remove.keys?(call, key) }

      attachment.value.nil? && Functions::Remove.names?(call, attachment.anchor)
    end

    private def reorder(
      node : Trees::Node,
      attribute : Attributes::Attribute,
      reordering : Functions::ReorderingFunction,
      value : Declarations::Value,
      context : Functions::Context,
      state : Transforming::RunState,
    ) : Nil
      held = attached(node, attribute)
      sorted = reordering.attachments(held, value, context)
      return state.errors << sorted if sorted.is_a?(Error)

      node.attach(attribute.key, sorted, replace: true)
      record_mapped(state, node, Transforming::Action::Edit, unchanged: sorted == held)
      fill(node, attribute, state) if attribute.attaches_values?
    end

    private def gone?(
      attachment : Trees::Attachment,
      gone : Set(Trees::Attachment),
      gone_values : Set(Trees::Value),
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

      return found.nodes.map { |source| Trees::Attachment.new(source) } unless found.nodes.empty?

      given = Functions.bare_value(found) || return [] of Trees::Attachment
      kept_values(given.as_a? || [given], selected(value, context))
    end

    private def selected(value : Declarations::Value, context : Functions::Context) : Array(Trees::Attachment)
      call = value
      while call.kind.call?
        function = call.reading
        return function.attachments(call, context) if function.is_a?(Functions::Select)

        call = call.args.first? || break
      end

      [] of Trees::Attachment
    end

    private def kept_values(values : Array(Trees::Value), found : Array(Trees::Attachment)) : Array(Trees::Attachment)
      left = found.dup
      values.compact_map do |item|
        at = left.index { |attachment| attachment.value == item } || next

        left.delete_at(at)
      end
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

    private def clear_values(
      node : Trees::Node,
      attribute : Attributes::Attribute,
      state : Transforming::RunState,
    ) : Nil
      state.requests.fill_again(node, attribute.key)
      node.fills(attribute.key).clear
      node.write_attribute(attribute.key, nil)
    end

    private def ask_mapped(node : Trees::Node, attribute : Attributes::Attribute, state : Transforming::RunState) : Nil
      state.requests.ask_mapped(node, attribute.key, syntax.position)
    end

    private def auto_values(node : Trees::Node, attribute : Attributes::Attribute) : Nil
      return if node.attachments(attribute.key).try(&.any?) || node.values.has_key?(attribute.key)

      default = attribute.default.try(&.clone)
      node.write_attribute(attribute.key, default || attribute.empty_value(syntax))
    end

    private def found_none(node : Trees::Node, attribute : Attributes::Attribute) : Nil
      hold_empty(node, attribute) unless attribute.missing_empty?
    end

    private def hold_empty(node : Trees::Node, attribute : Attributes::Attribute) : Nil
      empty = attribute.empty_collection
      return if empty.nil? || node.values.has_key?(attribute.key)
      return node.hold_items(attribute.key) unless attribute.attaches_values?

      node.write_attribute(attribute.key, empty)
    end

    private def fill(node : Trees::Node, attribute : Attributes::Attribute, state : Transforming::RunState) : Nil
      fills = node.fills(attribute.key)
      fills.clear
      state.requests.fill_again(node, attribute.key)
      shape = attribute.shape
      shape ? shape.implies_auto { implied_fills(node, attribute, fills) } : implied_fills(node, attribute, fills)

      node.edit_attribute(attribute.key, attribute.packed(node.loaded_entries(attribute.key) + fills.values))
    end

    private def implied_fills(
      node : Trees::Node, attribute : Attributes::Attribute, fills : Hash(Trees::Attachment, {String, Trees::Value}),
    ) : Nil
      attached(node, attribute).each do |attachment|
        value = attachment.value_for(attribute) || next
        fills[attachment] = {attachment.entry_key, value}
      end
    end

    private def drop_waiting(node : Trees::Node, attribute : Attributes::Attribute) : Nil
      return if attribute.attaches_values?

      return unless attribute.shape

      node.delete(attribute.key) if attribute.missing_empty? || node.items(attribute.key).empty?
    end

    private def hold_waiting(node : Trees::Node, attribute : Attributes::Attribute) : Nil
      return if attribute.attaches_values? || attribute.missing_empty?

      node.hold_items(attribute.key) if attribute.shape
    end
  end
end
