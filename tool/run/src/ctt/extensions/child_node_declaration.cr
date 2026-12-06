module Ctt::Extensions
  struct ChildNodeDeclaration
    EMPTIED = "[]"

    def given?(node : Trees::Node, attribute : Attributes::Attribute) : Bool
      attribute.collection.single? && super
    end

    def kept_action : Transforming::Action
      Transforming::Action::Add
    end

    def run(node : Trees::Node, attribute : Attributes::Attribute, state : Transforming::RunState) : Nil
      tree, index, history, errors = state.tree, state.index, state.history, state.errors
      attribute_key = attribute.key
      node_type = tree.schema.node_type(attribute) || return
      state.requests.building(syntax.position, node) if state.read_root && !rule.allows?(NothingBuiltError::CODE)
      values = syntax.values
      return list(node, attribute_key, node_type, state) unless attribute.collection.single?

      if values.size > 1
        return errors << Attributes::TooManyValuesError.new(
          syntax.value.position,
          name,
          values.size,
          node,
        )
      end

      existing = node.child(name)
      cleared = value.try(&.raw.nil?)
      if auto && existing
        filled = node.attachments(attribute_key) ? tree.fill_defaults(existing) : false

        return history.record(node, self, Transforming::Action::Add, built: (existing if filled), unchanged: !filled)
      end
      if existing && compiled.auto_block?
        add_block(existing)

        return history.record(node, self, Transforming::Action::Add, unchanged: true)
      end

      attached = node.attachments(attribute_key).try(&.last?) if auto
      return build_on(node, attribute_key, node_type, attached, state) if attached
      return history.record(node, self, Transforming::Action::Remove, unchanged: true) if cleared && !existing

      if !cleared && (attachment = given_attachments(node, attribute_key, state).try(&.last?))
        return build_on_attachments(node, attribute_key, node_type, [attachment], compiled, state)
      end

      found_nodes(compiled, node, state).try { |error| return errors << error }
      key = key_text(compiled, node, state)
      return errors << key if key.is_a?(Error)

      at = ChildNodeDeclaration.key_of(syntax.value).try(&.position)
      taken(node, attribute_key, key, at).try { |error| return errors << error }

      if existing && !cleared
        renew(existing, state)
        add_block(existing)
        give_key(existing, key, tree)

        return history.record(node, self, Transforming::Action::Add, built: existing)
      end

      unmapped = node.attachments(attribute_key).nil? && !node.detached?(attribute_key)
      source = node.attachment if unmapped
      return sourceless(node, state) if state.read_root && !cleared && source.nil?

      drop([existing], state) if existing
      built = tree.build(node_type, node, attribute_key, filled: auto || compiled.auto_block?, attachment: source) unless cleared
      built.try do |child|
        add_block(child)
        give_key(child, key, tree)
      end

      history.record(node, self, built ? Transforming::Action::Add : Transforming::Action::Remove, built: built)
    end

    private def add_block(child : Trees::Node) : Nil
      child.add_block(syntax.value.position) if syntax.value.kind.block?
    end

    private def give_key(child : Trees::Node, key : String?, tree : Trees::Tree) : Nil
      key = key || return

      tree.give_id(child, key)
    end

    private def renew(child : Trees::Node, state : Transforming::RunState) : Nil
      child.built_rank = state.tree.building_rank
      id = child.node_type.id_attribute_key
      child.json.select! { |key, _| key == id }
      drop(child.children, state)
    end

    private def list(
      node : Trees::Node,
      attribute_key : String,
      node_type : Schemas::NodeType,
      state : Transforming::RunState,
    ) : Nil
      history = state.history
      if auto
        attached = node.attachments(attribute_key)
        return build_attached(node, attribute_key, node_type, attached, state) if attached

        if node.json.has_key?(attribute_key)
          return history.record(node, self, Transforming::Action::Add, unchanged: true)
        end

        node.write_attribute(attribute_key, JSON::Any.new([] of JSON::Any))

        return history.record(node, self, Transforming::Action::Add, EMPTIED)
      end

      value = compiled
      reordering = value.list.as?(Functions::ReorderingFunction)
      return reorder(node, attribute_key, reordering, state) if reordering
      return remove(node, attribute_key, state) if value.list
      if value.kind.empty? || value.kind.null?
        filtered = node.attachments(attribute_key) if syntax.place.try(&.kept)
        return clear_filtered(node, attribute_key, node_type, filtered, state) if filtered

        return clear(node, attribute_key, state)
      end

      if attachments = given_attachments(node, attribute_key, state)
        if values.size > 1
          return state.errors << Attributes::AttachedListError.new(syntax.value.position, name, "list")
        end

        return build_on_attachments(node, attribute_key, node_type, attachments, values.first, state)
      end

      values.each do |entry|
        if found = found_nodes(entry, node, state)
          next state.errors << found
        end

        written = ChildNodeDeclaration.key_of(entry)
        keys = written.try { |call| Functions.keys(call, state.context(node)) if call.kind.call? }
        keys ||= [written.try(&.text)]
        next state.errors << keys if keys.is_a?(Error)

        keys.each do |key|
          next keep(node, state) if kept?(node, attribute_key, entry, key)

          add_entry(node, attribute_key, node_type, entry, key, state)
        end
      end
    end

    private def kept?(node : Trees::Node, attribute_key : String, entry : Declarations::Value, key : String?) : Bool
      return false unless entry.syntax.default || syntax.default
      return node.json.has_key?(attribute_key) unless key

      !keyed(node, attribute_key, key).nil?
    end

    private def add_entry(
      node : Trees::Node,
      attribute_key : String,
      node_type : Schemas::NodeType,
      entry : Declarations::Value,
      key : String?,
      state : Transforming::RunState,
    ) : Nil
      if error = taken(node, attribute_key, key, ChildNodeDeclaration.key_of(entry).try(&.position))
        return state.errors << error
      end

      existing = keyed(node, attribute_key, key)
      if existing && entry.auto_block?
        existing.add_block(entry.position)

        return keep(node, state)
      end

      if existing
        renew(existing, state)
        give_key(existing, key, state.tree) if existing.id.generated?
        existing.add_block(entry.position)
        built = existing
      else
        return sourceless(node, state) if state.read_root

        built = state.tree.build(node_type, node, attribute_key, entry.position, filled: entry.auto_block?)
        give_key(built, key, state.tree)
      end

      state.history.record(node, self, Transforming::Action::Add, built: built)
    end

    private def sourceless(node : Trees::Node, state : Transforming::RunState) : Nil
      state.requests.sourceless(syntax.position, node, syntax.property, rule.text) unless rule.allows?(NothingBuiltError::CODE)
    end

    private def build_on(
      node : Trees::Node, attribute_key : String, node_type : Schemas::NodeType, attachment : Trees::Attachment,
      state : Transforming::RunState,
      block : Position? = nil,
      filled : Bool = true,
    ) : Nil
      if key = attachment.key
        at = syntax.value.position
        return state.errors << Trees::GeneratedIdError.new(at, node_type.keyword, key) unless node_type.id_attribute_key
        taken(node, attribute_key, key, at).try { |clash| return state.errors << clash }
      end

      built = state.tree.build(node_type, node, attribute_key, block, filled: filled, attachment: attachment)
      attachment.key.try { |key| give_key(built, key, state.tree) }
      state.history.record(node, self, Transforming::Action::Add, built: built)
    end

    private def build_attached(
      node : Trees::Node,
      attribute_key : String,
      node_type : Schemas::NodeType,
      attachments : Array(Trees::Attachment),
      state : Transforming::RunState,
    ) : Nil
      built_from = node.items(attribute_key).compact_map(&.attachment).to_set
      at = syntax.value.position
      placed = !built_from.empty?
      place = syntax.place
      attachments.each_with_index do |attachment, index|
        next unless place.nil? || place.keeps?(attachments, index)
        next if node.tried?(attribute_key, attachment)
        next fill_built(node, attribute_key, attachment, state) if built_from.includes?(attachment)

        if key = attachment.key
          error = Trees::GeneratedIdError.new(at, node_type.keyword, key) unless node_type.id_attribute_key
          error ||= taken(node, attribute_key, key, at)
          if error
            node.tried << {attribute_key, attachment}
            next state.errors << error
          end

          if loaded = keyed(node, attribute_key, key)
            if (earlier = loaded.attachment) && earlier != attachment && attachments.includes?(earlier)
              node.tried << {attribute_key, attachment}
              next state.errors << Trees::DuplicateIdError.new(at, attribute_key.naming.kebab, key)
            end

            renew(loaded, state)
            loaded.attachment = attachment
            placed = true
            next state.history.record(node, self, Transforming::Action::Add, built: loaded)
          end
        end

        build_on(node, attribute_key, node_type, attachment, state, at)
      end
      in_attachment_order(node, attribute_key, attachments) if placed
    end

    private def fill_built(node : Trees::Node, attribute_key : String, attachment : Trees::Attachment, state : Transforming::RunState) : Nil
      built = node.items(attribute_key).find { |item| item.attachment == attachment } || return
      return unless state.tree.fill_defaults(built)

      state.history.record(node, self, Transforming::Action::Add, built: built)
    end

    private def in_attachment_order(node : Trees::Node, attribute_key : String, attachments : Array(Trees::Attachment)) : Nil
      held = node.json[attribute_key]?.try(&.as_a?) || return
      rank = attachments.each_with_index.to_h { |attachment, index| {attachment, index} }
      items = node.items(attribute_key).to_h { |item| {item.json.object_id, item} }
      slots = held.each_index.select do |index|
        held[index].as_h?.try { |object| items[object.object_id]? }.try { |item| rank.has_key?(item.attachment) }
      end.to_a
      return if slots.size < 2

      sorted = slots.map { |index| held[index] }.sort_by! { |value| rank[items[value.as_h.object_id].attachment] }
      slots.each_with_index { |slot, at| held[slot] = sorted[at] }
      node.order_items(attribute_key, held.compact_map { |value| value.as_h?.try { |object| items[object.object_id]? } })
    end

    private def found_nodes(entry : Declarations::Value, node : Trees::Node, state : Transforming::RunState) : Error?
      return nil unless entry.reading

      result = entry.evaluate(state.context(self, node))
      return nil if result.error || result.nodes.empty?

      Extensions::FillOutsideMapError.new(entry.position, name, entry.text)
    end

    private def given_attachments(
      node : Trees::Node,
      attribute_key : String,
      state : Transforming::RunState,
    ) : Array(Trees::Attachment)?
      return nil unless state.read_root

      attachments = node.attachments(attribute_key) || return nil

      attachments unless attachments.empty?
    end

    private def build_on_attachments(
      node : Trees::Node,
      attribute_key : String,
      node_type : Schemas::NodeType,
      attachments : Array(Trees::Attachment),
      entry : Declarations::Value,
      state : Transforming::RunState,
    ) : Nil
      held = node.children.select { |child| child.attribute == attribute_key }
      built_from = held.to_h { |item| {item.attachment, item} }
      at = ChildNodeDeclaration.key_of(entry).try(&.position) || entry.position
      place = syntax.place
      given = Set(String).new
      attachments.each_with_index do |attachment, index|
        next unless place.nil? || place.keeps?(attachments, index)

        written = attached_key(entry, node, attachment, state)
        key = written.as?(String)
        error = written.as?(Error)
        if key
          error ||= Trees::DuplicateIdError.new(at, attribute_key.naming.kebab, key) unless given.add?(key)
          error ||= Trees::GeneratedIdError.new(at, node_type.keyword, key) unless node_type.id_attribute_key
          error ||= taken(node, attribute_key, key, at)
        end
        if error
          node.tried << {attribute_key, attachment}
          next state.errors << error
        end

        if existing = built_from[attachment]? || keyed(node, attribute_key, key)
          next keep(node, state) if entry.syntax.default || syntax.default
          if entry.auto_block?
            existing.add_block(entry.position)
            next keep(node, state)
          end

          renew(existing, state)
          existing.attachment = attachment
          existing.add_block(entry.position)
          give_key(existing, key, state.tree)
          next state.history.record(node, self, Transforming::Action::Add, built: existing)
        end

        single = node.node_type.attribute_named(name).try(&.collection.single?) || false
        built = state.tree.build(node_type, node, attribute_key, (entry.position unless single), filled: entry.auto_block?, attachment: attachment)
        built.add_block(entry.position) if single
        give_key(built, key || attachment.key, state.tree)
        state.history.record(node, self, Transforming::Action::Add, built: built)
      end
    end

    private def attached_key(
      entry : Declarations::Value,
      node : Trees::Node,
      attachment : Trees::Attachment,
      state : Transforming::RunState,
    ) : String | Error | Nil
      key = ChildNodeDeclaration.key_of(entry) || return nil
      return key.text unless key.kind.call?

      reading = state.context(node).copy_with(node: attachment.anchor, entry: attachment.entry, held: attachment.value)
      Functions.key(key, reading)
    end

    private def keyed(node : Trees::Node, attribute_key : String, key : String?) : Trees::Node?
      key = key || return nil

      node.items(attribute_key).find { |item| item.id.text == key }
    end

    private def taken(
      node : Trees::Node,
      attribute_key : String,
      key : String?,
      at : Position?,
    ) : Trees::DuplicateIdError?
      key = key || return nil
      holder = node.children.find { |child| child.attribute != attribute_key && child.id.text == key } || return nil

      holding = holder.attribute.to_s.naming.kebab
      name = attribute_key.naming.kebab
      Trees::DuplicateIdError.new(at.not_nil!, name, key, holding)
    end

    private def key_text(
      entry : Declarations::Value,
      node : Trees::Node,
      state : Transforming::RunState,
    ) : String | Error | Nil
      key = ChildNodeDeclaration.key_of(entry) || return nil
      return key.text unless key.kind.call?

      Functions.key(key, state.context(node))
    end

    private def reorder(
      node : Trees::Node,
      attribute_key : String,
      reordering : Functions::ReorderingFunction,
      state : Transforming::RunState,
    ) : Nil
      if state.read_root && node.attachments(attribute_key).try(&.empty?) == false
        return state.errors << Attributes::AttachedListError.new(syntax.value.position, name, "list")
      end

      moved = reordering.reorder_children(node, attribute_key, compiled, state.context(self, node))
      return state.errors << moved if moved.is_a?(Error)

      state.history.record(node, self, Transforming::Action::Edit, unchanged: !moved)
    end

    private def remove(node : Trees::Node, attribute_key : String, state : Transforming::RunState) : Nil
      context = state.context(self, node)
      items = node.items(attribute_key)
      taken = (items & compiled.evaluate(context).nodes) | items.select { |item| Functions::Remove.names?(compiled, item) }
      drop(taken, state)

      state.history.record(node, self, Transforming::Action::Remove, unchanged: taken.empty?)
    end

    private def clear_filtered(
      node : Trees::Node,
      attribute_key : String,
      node_type : Schemas::NodeType,
      attachments : Array(Trees::Attachment),
      state : Transforming::RunState,
    ) : Nil
      place = syntax.place.not_nil!
      attachments.each_with_index do |attachment, at|
        next unless place.keeps?(attachments, at)

        node.tried << {attribute_key, attachment}
        existing = node.items(attribute_key).find { |item| item.attachment == attachment }
        next drop_item(node, existing, state) unless compiled.kind.empty?
        next build_on(node, attribute_key, node_type, attachment, state, syntax.value.position, filled: false) unless existing

        renew(existing, state)
        state.history.record(node, self, Transforming::Action::Add, built: existing)
      end
      in_attachment_order(node, attribute_key, attachments)
    end

    private def drop_item(node : Trees::Node, existing : Trees::Node?, state : Transforming::RunState) : Nil
      drop([existing], state) if existing
      state.history.record(node, self, Transforming::Action::Remove, unchanged: existing.nil?)
    end

    private def clear(node : Trees::Node, attribute_key : String, state : Transforming::RunState) : Nil
      emptied = syntax.value.kind.empty?
      held = node.json[attribute_key]?.try(&.as_a?)
      unchanged = emptied ? held.try(&.empty?) == true : held.nil?
      unless unchanged
        drop(node.items(attribute_key), state)
        node.restart_numbers(attribute_key)
        node.write_attribute(attribute_key, (JSON::Any.new([] of JSON::Any) if emptied))
      end

      state.history.record(node, self, Transforming::Action::Remove, emptied ? EMPTIED : "null", unchanged: unchanged)
    end

    private def drop(nodes : Enumerable(Trees::Node), state : Transforming::RunState) : Nil
      state.tree.remove(nodes.to_a.dup)
    end
  end
end
