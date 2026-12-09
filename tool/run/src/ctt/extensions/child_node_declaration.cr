module Ctt::Extensions
  struct ChildNodeDeclaration
    def implied?(target_rules : Set(Position)) : Bool
      !target_rules.includes?(rule.position)
    end

    EMPTIED = "[]"

    def given?(node : Trees::Node, attribute : Attributes::Attribute) : Bool
      attribute.collection.single? && super
    end

    def kept_action : Transforming::Action
      Transforming::Action::Add
    end

    private def own_slot?(node : Trees::Node, attribute : Attributes::Attribute) : Bool
      true
    end

    def run(node : Trees::Node, attribute : Attributes::Attribute, state : Transforming::RunState) : Nil
      tree, index, history, errors = state.tree, state.index, state.history, state.errors
      attribute_key = attribute.key
      node_type = named_type(tree.schema.node_types(attribute)) || return
      node.forget_role(attribute_key)
      state.requests.building(syntax.position, node) if state.read_root && !rule.allows?(NothingBuiltError::CODE)
      values = syntax.values
      return list(node, attribute, node_type, state) unless attribute.collection.single?

      if values.size > 1
        return errors << Attributes::TooManyValuesError.new(
          syntax.value.position,
          name,
          values.size,
          node,
        )
      end

      node.free_slot(attribute_key)
      held_value = node.values[attribute_key]?.is_a?(Trees::Value)
      existing = node.child(name)
      cleared = value.try(&.none?)
      state.requests.withdraw(node, attribute_key) if cleared
      if auto && existing
        filled = node.attachments(attribute_key) ? tree.fill_defaults(existing) : false

        return history.record(node, self, Transforming::Action::Add, built: (existing if filled), unchanged: !filled)
      end
      if existing && compiled.auto_block?
        add_block(existing)

        return history.record(node, self, Transforming::Action::Add, unchanged: true)
      end

      return ask(node, attribute, state) if auto && attribute.union
      attached = node.attachments(attribute_key).try(&.last?) if auto
      return build_on(node, attribute_key, node_type, attached, state) if attached
      if cleared && held_value
        node.delete(attribute_key)

        return history.record(node, self, Transforming::Action::Remove)
      end

      return history.record(node, self, Transforming::Action::Remove, unchanged: true) if cleared && !existing

      if !cleared && (attachment = given_attachments(node, attribute_key, state).try(&.last?))
        return build_on_attachments(node, attribute_key, node_type, [attachment], compiled, state)
      end

      found_nodes(compiled, node, state).try { |error| return errors << error }
      key = key_text(compiled, node, state)
      return errors << key if key.is_a?(Error)

      at = ChildNodeDeclaration.key_of(syntax.value).try(&.position)
      taken(node, attribute_key, key, at).try { |error| return errors << error }

      if existing && !cleared && existing.node_type.name != node_type.name
        key ||= existing.given_id.presence if node_type.id_attribute_key
      elsif existing && !cleared
        renew(node, existing, state)
        add_block(existing)
        give_key(existing, key, tree)

        return history.record(node, self, Transforming::Action::Add, built: existing)
      end

      unmapped = node.attachments(attribute_key).nil? && !node.detached?(attribute_key)
      source = node.attachment if unmapped
      return sourceless(node, state) if state.read_root && !cleared && source.nil?

      drop(node, [existing], state) if existing
      unless cleared
        built = tree.build(node_type, node, attribute_key, filled: auto || compiled.auto_block?, attachment: source)
      end
      built.try do |child|
        add_block(child)
        give_key(child, key, tree)
      end

      history.record(node, self, built ? Transforming::Action::Add : Transforming::Action::Remove, built: built)
    end

    private def ask(node : Trees::Node, attribute : Attributes::Attribute, state : Transforming::RunState) : Nil
      state.requests.ask(node, attribute.key, syntax.position) unless attribute.required?

      state.history.record(node, self, Transforming::Action::Add, unchanged: true)
    end

    private def named_type(children : Array(Schemas::NodeType)) : Schemas::NodeType?
      entry_type(children, compiled) || children.first?
    end

    private def add_block(child : Trees::Node) : Nil
      child.add_block(syntax.value.position) if syntax.value.kind.block?
    end

    private def give_key(child : Trees::Node, key : String?, tree : Trees::Tree) : Nil
      key = key || return

      tree.give_id(child, key)
    end

    private def renew(node : Trees::Node, child : Trees::Node, state : Transforming::RunState) : Nil
      child.built_rank = state.tree.building_rank
      id = child.node_type.id_attribute_key
      held = child.children
      writes = child.node_type.attributes.each_value.select(&.relation).map do |attribute|
        CrossLinks::RelationWrite.new(child, attribute, self, state)
      end.to_a
      child.unlink_all
      child.values.select! { |key, _| key == id }
      child.children_changed
      writes.each(&.execute)
      drop(node, held, state)
    end

    private def list(
      node : Trees::Node,
      attribute : Attributes::Attribute,
      node_type : Schemas::NodeType,
      state : Transforming::RunState,
    ) : Nil
      attribute_key = attribute.key
      history = state.history
      if auto
        attached = node.attachments(attribute_key)
        return fill_attached(node, attribute, attached, state) if attached && attribute.union
        return build_attached(node, attribute_key, node_type, attached, state) if attached

        if node.values.has_key?(attribute_key)
          return history.record(node, self, Transforming::Action::Add, unchanged: true)
        end

        node.hold_items(attribute_key)

        return history.record(node, self, Transforming::Action::Add, EMPTIED)
      end

      value = compiled
      reordering = value.list.as?(Functions::ReorderingFunction)
      return reorder(node, attribute_key, reordering, state) if reordering
      return append(node, attribute_key, state) if value.list.is_a?(Functions::Append)
      return remove(node, attribute_key, state) if value.list
      if value.kind.empty? || value.kind.none?
        filtered = node.attachments(attribute_key) if syntax.place.try(&.kept)
        return clear_filtered(node, attribute_key, node_type, filtered, state) if filtered

        return clear(node, attribute_key, state)
      end

      if attachments = given_attachments(node, attribute_key, state)
        if values.size > 1
          return state.errors << Attributes::AttachedListError.new(syntax.value.position, name, "list")
        end

        if attribute.union.try(&.kind.item_given?(compiled, state.tree.schema))
          return place_attached(node, attribute_key, attachments, state)
        end

        return build_on_attachments(node, attribute_key, node_type, attachments, values.first, state)
      end

      kind = attribute.union.try(&.kind)
      children = state.tree.schema.node_types(attribute)
      part = -1
      lookup = KeyedChildren.new(node, attribute_key)
      values.each do |entry|
        if kind.try(&.item_given?(entry, state.tree.schema))
          next place_value(node, attribute_key, entry, part += 1, lookup, state)
        end
        if found = found_nodes(entry, node, state)
          next state.errors << found
        end

        written = ChildNodeDeclaration.key_of(entry)
        keys = written.try { |call| keys(call, node, node_type, state) if call.kind.call? }
        keys ||= [written.try(&.text)]
        next state.errors << keys if keys.is_a?(Error)

        keys.each do |key|
          next keep(node, state) if kept?(node, attribute_key, entry, key, lookup)

          add_entry(node, attribute_key, entry_type(children, entry) || node_type, entry, key, lookup, state)
        end
      end
    end

    private def place_attached(
      node : Trees::Node, attribute_key : String, attachments : Array(Trees::Attachment),
      state : Transforming::RunState,
    ) : Nil
      place = syntax.place
      items = node.hold_items(attribute_key)
      by_attachment, by_key = item_places(items)
      attachments.each_with_index do |attachment, index|
        next unless place.nil? || place.keeps?(attachments, index)

        key = attached_key(compiled, node, attachment, state) if compiled.kind.entry?
        next state.errors << key if key.is_a?(Error)

        state.requests.filled(node, attribute_key, index + 1)
        key ||= hash_key(node, attribute_key, attachment)
        at = by_attachment[attachment]? || key.try { |text| by_key[text]? }
        held = at.try { |found| items.all[found] }
        next keep(node, state) if held && (compiled.syntax.default || syntax.default)

        node.tried << {attribute_key, attachment}
        placed = Trees::Entry.new(Trees::NONE, key, slot)
        placed.attachment = attachment
        at = items.put_at(placed, at)
        by_attachment[attachment] = at
        key.try { |text| by_key[text] ||= at }
        drop(node, [held], state) if held.is_a?(Trees::Node)
        state.history.record(node, self, Transforming::Action::Add, slot: true)
      end
    end

    private def item_places(items : Trees::Items) : {Hash(Trees::Attachment, Int32), Hash(String, Int32)}
      by_attachment = {} of Trees::Attachment => Int32
      by_key = {} of String => Int32
      items.all.each_with_index do |item, at|
        item.attachment.try { |attachment| by_attachment[attachment] ||= at }
        item.key_text.try { |key| by_key[key] ||= at }
      end

      {by_attachment, by_key}
    end

    private def entry_type(children : Array(Schemas::NodeType), entry : Declarations::Value) : Schemas::NodeType?
      named = entry.type_name.try(&.text) || (entry.text if entry.kind.name?)

      children.find { |child| child.keyword == named }
    end

    private def place_value(
      node : Trees::Node, attribute_key : String, entry : Declarations::Value, part : Int32,
      lookup : KeyedChildren, state : Transforming::RunState,
    ) : Nil
      key = key_text(entry, node, state) if entry.kind.entry?
      return state.errors << key if key.is_a?(Error)
      return keep(node, state) if kept?(node, attribute_key, entry, key, lookup)

      held = lookup.keyed(key)
      at = node.hold_items(attribute_key).put_at(Trees::Entry.new(Trees::NONE, key, slot, part), lookup.place(key))
      lookup.placed(key, at)
      drop(node, [held], state) if held.is_a?(Trees::Node)
      state.history.record(node, self, Transforming::Action::Add, slot: true)
    end

    private def keys(
      call : Declarations::Value,
      node : Trees::Node,
      node_type : Schemas::NodeType,
      state : Transforming::RunState,
    ) : Array(String) | Error
      Functions.keys(call, state.context(node)) do
        Attributes::TypeMismatchError.new(call.position, name, [node_type.keyword], Attributes::JsonType::SHOWN)
      end
    end

    private def kept?(
      node : Trees::Node, attribute_key : String, entry : Declarations::Value, key : String?, lookup : KeyedChildren,
    ) : Bool
      return false unless entry.syntax.default || syntax.default
      return node.values.has_key?(attribute_key) unless key

      !lookup.keyed(key).nil?
    end

    private def add_entry(
      node : Trees::Node,
      attribute_key : String,
      node_type : Schemas::NodeType,
      entry : Declarations::Value,
      key : String?,
      lookup : KeyedChildren,
      state : Transforming::RunState,
    ) : Nil
      if error = taken(node, attribute_key, key, ChildNodeDeclaration.key_of(entry).try(&.position), lookup)
        return state.errors << error
      end

      existing = lookup.keyed_node(key)
      if existing && entry.auto_block?
        existing.add_block(entry.position)

        return keep(node, state)
      end

      if existing
        renew(node, existing, state)
        give_key(existing, key, state.tree) if existing.id.generated?
        existing.add_block(entry.position)
        built = existing
      else
        return sourceless(node, state) if state.read_root

        built = state.tree.build(node_type, node, attribute_key, entry.position, filled: entry.auto_block?)
        give_key(built, key, state.tree)
        key.try { |text| take_place(node.hold_items(attribute_key), built, text, lookup) }
        lookup.built(built)
      end

      state.history.record(node, self, Transforming::Action::Add, built: built)
    end

    private def take_place(items : Trees::Items, built : Trees::Node, key : String, lookup : KeyedChildren) : Nil
      return unless lookup.keyed(key).is_a?(Trees::Entry)

      at = lookup.place(key).not_nil!
      items.move_last(built, at)
      lookup.placed(key, at)
    end

    private def sourceless(node : Trees::Node, state : Transforming::RunState) : Nil
      return if rule.allows?(NothingBuiltError::CODE)

      state.requests.sourceless(syntax.position, node, syntax.property, rule.text)
    end

    private def build_on(
      node : Trees::Node, attribute_key : String, node_type : Schemas::NodeType, attachment : Trees::Attachment,
      state : Transforming::RunState,
      block : Position? = nil,
      filled : Bool = true,
      lookup : KeyedChildren? = nil,
    ) : Nil
      if key = attachment.key
        at = syntax.value.position
        return state.errors << Trees::GeneratedIdError.new(at, node_type.keyword, key) unless node_type.id_attribute_key
        taken(node, attribute_key, key, at, lookup).try { |clash| return state.errors << clash }
      end

      built = state.tree.build(node_type, node, attribute_key, block, filled: filled, attachment: attachment)
      attachment.key.try { |key| give_key(built, key, state.tree) }
      lookup.try(&.built(built))
      state.history.record(node, self, Transforming::Action::Add, built: built)
    end

    private def build_attached(
      node : Trees::Node,
      attribute_key : String,
      node_type : Schemas::NodeType,
      attachments : Array(Trees::Attachment),
      state : Transforming::RunState,
    ) : Nil
      built_from = {} of Trees::Attachment => Trees::Node
      node.items(attribute_key).each { |item| item.attachment.try { |attachment| built_from[attachment] ||= item } }
      attached = attachments.to_set
      lookup = KeyedChildren.new(node, attribute_key)
      at = syntax.value.position
      placed = !built_from.empty?
      place = syntax.place
      attachments.each_with_index do |attachment, index|
        next unless place.nil? || place.keeps?(attachments, index)
        next if node.tried?(attribute_key, attachment)
        if built = built_from[attachment]?
          next fill_built(node, built, state)
        end

        if key = attachment.key
          error = Trees::GeneratedIdError.new(at, node_type.keyword, key) unless node_type.id_attribute_key
          error ||= taken(node, attribute_key, key, at, lookup)
          if error
            node.tried << {attribute_key, attachment}
            next state.errors << error
          end

          if loaded = lookup.keyed_node(key)
            if (earlier = loaded.attachment) && earlier != attachment && attached.includes?(earlier)
              node.tried << {attribute_key, attachment}
              next state.errors << Trees::DuplicateIdError.new(at, attribute_key.naming.kebab, key)
            end

            renew(node, loaded, state)
            loaded.attachment = attachment
            placed = true
            next state.history.record(node, self, Transforming::Action::Add, built: loaded)
          end
        end

        build_on(node, attribute_key, node_type, attachment, state, at, lookup: lookup)
      end
      in_attachment_order(node, attribute_key, attachments) if placed
    end

    private def fill_built(node : Trees::Node, built : Trees::Node, state : Transforming::RunState) : Nil
      return unless state.tree.fill_defaults(built)

      state.history.record(node, self, Transforming::Action::Add, built: built)
    end

    private def fill_attached(
      node : Trees::Node, attribute : Attributes::Attribute, attachments : Array(Trees::Attachment),
      state : Transforming::RunState,
    ) : Nil
      attribute_key = attribute.key
      items = node.hold_items(attribute_key)
      held = items.all.compact_map(&.attachment).to_set
      place = syntax.place
      attachments.each_with_index do |attachment, index|
        next unless place.nil? || place.keeps?(attachments, index)
        next if node.tried?(attribute_key, attachment) || held.includes?(attachment)

        value = attachment.value
        fitting = value if value && Attributes::DataType.takes?(attribute.data_types, value)
        if fitting
          held << attachment
          next fill_value(node, attribute, attachment, fitting, state)
        end
        next unless syntax.value.auto?

        state.requests.leave_unfilled(node, attribute_key, index + 1, syntax.value.position)
        state.history.record(node, self, Transforming::Action::Add, unchanged: true)
      end
      in_attachment_order(node, attribute_key, attachments)
    end

    private def fill_value(
      node : Trees::Node, attribute : Attributes::Attribute, attachment : Trees::Attachment, value : Trees::Value,
      state : Transforming::RunState,
    ) : Nil
      entry = Trees::Entry.new(value, union_key(attribute, attachment))
      entry.attachment = attachment
      node.hold_items(attribute.key) << entry
      state.history.record(node, self, Transforming::Action::Add, value)
    end

    private def hash_key(node : Trees::Node, attribute_key : String, attachment : Trees::Attachment) : String?
      attribute = node.node_type.attribute(attribute_key) || return nil

      union_key(attribute, attachment) if attribute.union
    end

    private def union_key(attribute : Attributes::Attribute, attachment : Trees::Attachment) : String?
      attachment.held_key || attachment.anchor.id.text if attribute.collection.hash?
    end

    private def in_attachment_order(
      node : Trees::Node,
      attribute_key : String,
      attachments : Array(Trees::Attachment),
    ) : Nil
      held = node.values[attribute_key]?.as?(Trees::Items).try(&.all) || return
      rank = attachments.each_with_index.to_h { |attachment, index| {attachment, index} }
      slots = held.each_index.select { |index| held[index].attachment.try { |on| rank.has_key?(on) } }.to_a
      return if slots.size < 2

      sorted = slots.map { |index| held[index] }.sort_by! { |item| rank[item.attachment.not_nil!] }
      ordered = held.dup
      slots.each_with_index { |slot, at| ordered[slot] = sorted[at] }
      node.order_all_items(attribute_key, ordered)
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
      held = node.children_of(attribute_key)
      built_from = held.to_h { |item| {item.attachment, item} }
      lookup = KeyedChildren.new(node, attribute_key)
      at = ChildNodeDeclaration.key_of(entry).try(&.position) || entry.position
      place = syntax.place
      given = Set(String).new
      attachments.each_with_index do |attachment, index|
        next unless place.nil? || place.keeps?(attachments, index)

        state.requests.filled(node, attribute_key, index + 1)
        written = attached_key(entry, node, attachment, state)
        key = written.as?(String)
        error = written.as?(Error)
        if key
          error ||= Trees::DuplicateIdError.new(at, attribute_key.naming.kebab, key) unless given.add?(key)
          error ||= Trees::GeneratedIdError.new(at, node_type.keyword, key) unless node_type.id_attribute_key
          error ||= taken(node, attribute_key, key, at, lookup)
        end
        if error
          node.tried << {attribute_key, attachment}
          next state.errors << error
        end

        if existing = built_from[attachment]? || lookup.keyed_node(key)
          next keep(node, state) if entry.syntax.default || syntax.default
          if entry.auto_block?
            existing.add_block(entry.position)
            next keep(node, state)
          end

          renew(node, existing, state)
          existing.attachment = attachment
          existing.add_block(entry.position)
          give_key(existing, key, state.tree)
          next state.history.record(node, self, Transforming::Action::Add, built: existing)
        end

        single = node.node_type.attribute_named(name).try(&.collection.single?) || false
        built = state.tree.build(
          node_type, node, attribute_key, (entry.position unless single),
          filled: entry.auto_block?, attachment: attachment,
        )
        built.add_block(entry.position) if single
        give_key(built, key || attachment.key || hash_key(node, attribute_key, attachment), state.tree)
        lookup.built(built)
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

    private def taken(
      node : Trees::Node,
      attribute_key : String,
      key : String?,
      at : Position?,
      lookup : KeyedChildren? = nil,
    ) : Trees::DuplicateIdError?
      key = key || return nil
      holder = lookup ? lookup.holder(key) : node.children.find { |child| held_elsewhere?(child, attribute_key, key) }
      holder = holder || return nil

      holding = holder.attribute.to_s.naming.kebab
      name = attribute_key.naming.kebab
      Trees::DuplicateIdError.new(at.not_nil!, name, key, holding)
    end

    private def held_elsewhere?(child : Trees::Node, attribute_key : String, key : String) : Bool
      child.attribute != attribute_key && child.id.text == key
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
      named = items.select { |item| Functions::Remove.names?(compiled, item) }
      result = compiled.evaluate(context)
      result.error.try { |error| return state.errors << error }

      taken = (items & result.nodes) | named
      gone = removed_entries(node, attribute_key, result)
      drop(node, taken, state)

      state.history.record(node, self, Transforming::Action::Remove, unchanged: taken.empty? && !gone)
    end

    private def removed_entries(node : Trees::Node, attribute_key : String, result : Functions::Result) : Bool
      held = node.values[attribute_key]?.as?(Trees::Items) || return false
      values = result.value.try { |given| Functions.items(given).to_set } || Set(Trees::Value).new
      gone = false
      held.substitute do |item|
        next nil unless item.is_a?(Trees::Entry)
        next nil unless values.includes?(item.value) || item.key.try { |key| Functions::Remove.keys?(compiled, key) }

        gone = true
        [] of Trees::Item
      end

      gone
    end

    private def append(node : Trees::Node, attribute_key : String, state : Transforming::RunState) : Nil
      result = compiled.evaluate(state.context(self, node))
      result.error.try { |error| return state.errors << error }

      values = result.value.try { |given| Functions.items(given) } || [] of Trees::Value
      held = node.hold_items(attribute_key)
      values.each { |value| held << Trees::Entry.new(value) }
      state.history.record(node, self, Transforming::Action::Add, Trees::Value.new(values), unchanged: values.empty?)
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
        unless existing
          next build_on(node, attribute_key, node_type, attachment, state, syntax.value.position, filled: false)
        end

        renew(node, existing, state)
        state.history.record(node, self, Transforming::Action::Add, built: existing)
      end
      in_attachment_order(node, attribute_key, attachments)
    end

    private def drop_item(node : Trees::Node, existing : Trees::Node?, state : Transforming::RunState) : Nil
      drop(node, [existing], state) if existing
      state.history.record(node, self, Transforming::Action::Remove, unchanged: existing.nil?)
    end

    private def clear(node : Trees::Node, attribute_key : String, state : Transforming::RunState) : Nil
      emptied = syntax.value.kind.empty?
      held = node.values[attribute_key]?.as?(Trees::Items)
      unchanged = emptied ? held.try(&.empty?) == true : held.nil?
      unless unchanged
        drop(node, node.items(attribute_key), state)
        node.restart_numbers(attribute_key)
        node.delete(attribute_key)
        node.hold_items(attribute_key) if emptied
      end

      state.history.record(node, self, Transforming::Action::Remove, emptied ? EMPTIED : "null", unchanged: unchanged)
    end

    private def drop(node : Trees::Node, nodes : Enumerable(Trees::Node), state : Transforming::RunState) : Nil
      taken = nodes.to_a.dup
      CrossLinks::Roles.new(node, self, state).release(taken) { state.tree.remove(taken) }
    end
  end
end
