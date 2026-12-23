module Ctt::Extensions
  struct ChildNodeDeclaration
    def implied?(target_rules : Set(Position)) : Bool
      !target_rules.includes?(rule.position)
    end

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
      node_type = named_type(tree.schema.held_types(attribute)) || return
      history.start_attribute(node, name) if attribute.collection.single?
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

      if existing && compiled.auto_built? && existing.node_type == node_type
        existing.add_block(syntax.value.position)

        return history.record(node, self, Transforming::Action::Add, unchanged: true)
      end

      return ask(node, attribute, state) if auto && attribute.union
      attached = given_attachments(node, attribute_key, state).try(&.last?) if auto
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
      refused(node, attribute_key, node_type, key, at).try { |error| return errors << error }

      block = syntax.value.position if syntax.value.kind.block?
      if existing && !cleared && existing.node_type == node_type
        return build_child(node, attribute_key, node_type, existing, state, key: key, block: block)
      end

      unmapped = node.attachments(attribute_key).nil? && !node.detached?(attribute_key)
      source = node.attachment if unmapped
      return sourceless(node, state) if state.read_root && !cleared && source.nil?

      filled = auto || compiled.auto_built?
      if existing && !cleared
        return replace(
          node, attribute_key, node_type, existing, state,
          key: key, block: block, attachment: source, filled: filled,
        )
      end

      drop(node, [existing], state) if existing
      return history.record(node, self, Transforming::Action::Remove) if cleared

      build_child(
        node, attribute_key, node_type, nil, state,
        key: key, block: block, attachment: source, filled: filled,
      )
    end

    private def ask(node : Trees::Node, attribute : Attributes::Attribute, state : Transforming::RunState) : Nil
      return give_default(node, attribute, state) if attribute.default && !node.values.has_key?(attribute.key)

      state.requests.ask(node, attribute.key, syntax.position) unless attribute.required?

      state.history.record(node, self, Transforming::Action::Add)
    end

    private def give_default(
      node : Trees::Node, attribute : Attributes::Attribute, state : Transforming::RunState,
    ) : Nil
      default = attribute.default.not_nil!
      node.write_attribute(attribute.key, default.clone)

      state.history.record(node, self, Transforming::Action::Edit, default)
    end

    private def named_type(children : Array(Schemas::NodeType)) : Schemas::NodeType?
      entry_type(children, compiled) || children.first?
    end

    private def build_child(
      node : Trees::Node, attribute_key : String, node_type : Schemas::NodeType, existing : Trees::Node?,
      state : Transforming::RunState,
      key : String? = nil,
      block : Position? = nil,
      attachment : Trees::Attachment? = nil,
      filled : Bool = false,
      lookup : KeyedChildren? = nil,
    ) : Trees::Node
      single = node.node_type.single?(attribute_key)
      if existing
        renew(node, existing, state)
        attachment.try { |given| existing.attachment = given }
      end
      child = existing || state.tree.build(
        node_type, node, attribute_key, (block unless single), filled: filled, attachment: attachment)
      block.try { |at| child.add_block(at) } if existing || single
      give_key(child, key, state.tree)
      lookup.try(&.built(child)) unless existing
      state.history.record(node, self, Transforming::Action::Add, built: child)
      child
    end

    private def refused(
      node : Trees::Node, attribute_key : String, node_type : Schemas::NodeType, key : String?, at : Position?,
      lookup : KeyedChildren? = nil,
    ) : Error?
      key = key || return nil
      return Trees::GeneratedIdError.new(at.not_nil!, node_type.keyword, key) unless node_type.id_attribute_key

      taken(node, attribute_key, key, at, lookup)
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
      child.keep_values(id)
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
        return build_attached(node, attribute, node_type, attached, state) if attached
        return unless syntax.value.auto?
        if node.values.has_key?(attribute_key)
          return history.record(node, self, Transforming::Action::Add, unchanged: true)
        end
        return give_default(node, attribute, state) if attribute.default && attribute.shape.try(&.holds_one?)
        unless node.auto_gives_one?(attribute_key)
          node.hold_items(attribute_key)

          return history.record(node, self, Transforming::Action::Add, EMPTIED)
        end
        return ask(node, attribute, state) if attribute.union

        return build_one(node, attribute_key, node_type, state, nil, true)
      end

      value = compiled
      reordering = value.list.as?(Functions::ReorderingFunction)
      return reorder(node, attribute_key, reordering, state) if reordering
      return append(node, attribute_key, state) if value.list.is_a?(Functions::AddingFunction)
      return remove(node, attribute_key, state) if value.list
      if value.kind.empty? || value.kind.none?
        filtered = node.attachments(attribute_key) if syntax.place.try(&.kept)
        return clear_filtered(node, attribute_key, node_type, filtered, state) if filtered

        attachments = node.attachments(attribute_key)
        if attachments.nil? && state.read_root && !node.built?
          return state.errors << FillOutsideMapError.new(value.position, syntax.property, value.text, changes: true)
        end

        attachments.try &.each { |attachment| node.tried << {attribute_key, attachment} }
        return drop_picked(node, attribute_key, syntax.place.not_nil!, state) if syntax.drops_picked?

        return clear_held(node, attribute, value.kind.empty?, state)
      end

      if attachments = given_attachments(node, attribute_key, state)
        if values.size > 1
          return state.errors << Attributes::AttachedListError.new(syntax.value.position, name, "list")
        end

        if given_items.includes?(0)
          return place_attached(node, attribute_key, attachments, state)
        end

        return build_on_attachments(node, attribute_key, node_type, attachments, values.first, state)
      end

      children = state.tree.schema.held_types(attribute)
      part = -1
      lookup = KeyedChildren.new(node, attribute_key)
      values.each_with_index do |entry, at|
        if given_items.includes?(at)
          next place_value(node, attribute_key, entry, part += 1, lookup, state)
        end
        found = found_nodes(entry, node, state)
        next state.errors << found if found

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
      items = node.hold_items(attribute_key)
      by_attachment, by_key = item_places(items)
      hashed = node.node_type.attribute(attribute_key).try(&.collection.hash?)
      each_answered(node, attribute_key, attachments, state) do |attachment|
        key = attached_key(compiled, node, attachment, state) if compiled.kind.entry?
        next state.errors << key if key.is_a?(Error)

        key ||= attachment.entry_key if hashed && attachment.value.nil?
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
      named = entry.named_type.try(&.text)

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
      one = key.nil? && node.holds_one?(attribute_key)
      return sourceless(node, state) if held.nil? && state.read_root && !one

      take_held(node, attribute_key, state) if one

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
      call.keys_in(state.context(node)) do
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
      at = ChildNodeDeclaration.key_of(entry).try(&.position)
      refused(node, attribute_key, node_type, key, at, lookup).try { |error| return state.errors << error }

      existing = lookup.keyed_node(key)
      renewed = existing && existing.node_type == node_type
      if existing && renewed && entry.auto_built?
        existing.add_block(entry.position)

        return keep(node, state)
      end
      if existing.nil? && key.nil? && node.holds_one?(attribute_key)
        return build_one(node, attribute_key, node_type, state, entry.position, entry.auto_built?)
      end

      source = existing.try(&.attachment)
      return sourceless(node, state) if state.read_root && !renewed && source.nil?

      if existing && !renewed
        return replace(
          node, attribute_key, node_type, existing, state,
          key: key, block: entry.position, attachment: source, filled: entry.auto_built?,
        )
      end

      built = build_child(
        node, attribute_key, node_type, existing, state,
        key: key, block: entry.position, filled: entry.auto_built?, lookup: lookup,
      )
      key.try { |text| take_place(node.hold_items(attribute_key), built, text, lookup) } unless existing
    end

    private def take_held(node : Trees::Node, attribute_key : String, state : Transforming::RunState) : Nil
      items = node.values[attribute_key]?.as?(Trees::Items) || return
      taken = items.nodes
      drop(node, taken, state) unless taken.empty?
      items.drop_entries((0...items.all.size).to_set)
    end

    private def build_one(
      node : Trees::Node, attribute_key : String, node_type : Schemas::NodeType, state : Transforming::RunState,
      block : Position?, filled : Bool,
    ) : Nil
      held = node.items(attribute_key).first?
      if held && held.node_type == node_type
        build_child(node, attribute_key, node_type, held, state, block: block)

        return
      end

      take_held(node, attribute_key, state)
      source = node.attachment
      return sourceless(node, state) if state.read_root && source.nil?

      build_child(node, attribute_key, node_type, nil, state, block: block, attachment: source, filled: filled)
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
      key = attachment.key
      refused(node, attribute_key, node_type, key, syntax.value.position, lookup).try do |error|
        return state.errors << error
      end

      build_child(
        node, attribute_key, node_type, nil, state,
        key: key, block: block, attachment: attachment, filled: filled, lookup: lookup,
      )
    end

    private def build_attached(
      node : Trees::Node,
      attribute : Attributes::Attribute,
      node_type : Schemas::NodeType,
      attachments : Array(Trees::Attachment),
      state : Transforming::RunState,
    ) : Nil
      attribute_key = attribute.key
      if attachments.empty?
        node.hold_items(attribute_key) if syntax.value.auto? && !attribute.missing_empty?

        return
      end
      return if attachments.all? { |attachment| node.tried?(attribute_key, attachment) }

      built_from = {} of Trees::Attachment => Trees::Item
      node.held(attribute_key).each { |item| item.attachment.try { |attachment| built_from[attachment] ||= item } }
      attached = attachments.to_set
      lookup = KeyedChildren.new(node, attribute_key)
      at = syntax.value.position
      default = attribute.default.try(&.clone)
      placed = !built_from.empty?
      each_kept(attachments, place_at(node, state)) do |attachment, index|
        next if node.tried?(attribute_key, attachment)
        if built = built_from[attachment]?
          next built.as?(Trees::Node).try { |child| fill_built(node, child, state) }
        end
        if asked = asked_value(attribute, attachment, default)
          placed = true
          next fill_value(node, attribute, attachment, asked, state)
        end
        if attribute.union
          next unless syntax.value.auto?

          state.requests.leave_unfilled(node, attribute_key, index + 1, syntax.value.position)
          next state.history.record(node, self, Transforming::Action::Add, unchanged: true)
        end

        key = attachment.key
        error = refused(node, attribute_key, node_type, key, at, lookup)
        loaded = lookup.keyed_node(key) unless error
        if loaded && (earlier = loaded.attachment) && earlier != attachment && attached.includes?(earlier)
          error = Trees::DuplicateIdError.new(at, attribute_key.naming.kebab, key.not_nil!)
        end
        if error
          node.tried << {attribute_key, attachment}
          next state.errors << error
        end

        placed = true if loaded
        build_child(
          node, attribute_key, node_type, loaded, state,
          key: key, block: (at unless loaded), attachment: attachment, filled: true, lookup: lookup,
        )
      end
    end

    private def fill_built(node : Trees::Node, built : Trees::Node, state : Transforming::RunState) : Nil
      return unless state.tree.fill_defaults(built)

      state.history.record(node, self, Transforming::Action::Add, built: built)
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

    private def union_key(attribute : Attributes::Attribute, attachment : Trees::Attachment) : String?
      attachment.entry_key if attribute.collection.hash?
    end

    private def found_nodes(entry : Declarations::Value, node : Trees::Node, state : Transforming::RunState) : Error?
      return nil unless entry.reading

      result = entry.evaluate(state.context(self, node))
      return nil if result.error || result.nodes.empty?

      FillOutsideMapError.new(entry.position, syntax.property, entry.text)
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
      given = Set(String).new
      each_answered(node, attribute_key, attachments, state) do |attachment|
        written = attached_key(entry, node, attachment, state)
        key = written.as?(String)
        error = written.as?(Error)
        if key
          error ||= Trees::DuplicateIdError.new(at, attribute_key.naming.kebab, key) unless given.add?(key)
          error ||= refused(node, attribute_key, node_type, key, at, lookup)
        end
        if error
          node.tried << {attribute_key, attachment}
          next state.errors << error
        end

        existing = built_from[attachment]? || lookup.keyed_node(key)
        if existing
          next keep(node, state) if entry.syntax.default || syntax.default
          if entry.auto_built? && existing.node_type == node_type
            existing.add_block(entry.position)
            next keep(node, state)
          end
          unless existing.node_type == node_type
            next replace(
              node, attribute_key, node_type, existing, state,
              key: key, block: entry.position, attachment: attachment, filled: entry.auto_built?,
            )
          end
        else
          key ||= attachment.key
        end

        build_child(
          node, attribute_key, node_type, existing, state,
          key: key, block: entry.position, attachment: attachment, filled: entry.auto_built?, lookup: lookup,
        )
      end
    end

    private def replace(
      node : Trees::Node, attribute_key : String, node_type : Schemas::NodeType, existing : Trees::Node,
      state : Transforming::RunState,
      key : String?, block : Position?, attachment : Trees::Attachment?, filled : Bool,
    ) : Nil
      key ||= existing.given_id.presence if node_type.id_attribute_key
      child = build_child(
        node, attribute_key, node_type, nil, state,
        block: block, attachment: attachment, filled: filled,
      )
      node.values[attribute_key]?.as?(Trees::Items).try(&.put(child, existing))
      drop(node, [existing], state)
      give_key(child, key, state.tree)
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
      key.key_in(reading)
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

      key.key_in(state.context(node))
    end

    private def reorder(
      node : Trees::Node,
      attribute_key : String,
      reordering : Functions::ReorderingFunction,
      state : Transforming::RunState,
    ) : Nil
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
      held = node.values[attribute_key]?.as?(Trees::Items)
      before = held.try(&.all.size)
      edited = edit_items(held, result, context)
      return state.errors << edited if edited.is_a?(Error)

      gone = held.try(&.all.size) != before
      drop(node, taken, state)

      state.history.record(node, self, Transforming::Action::Remove, unchanged: taken.empty? && !gone)
    end

    private def edit_items(
      held : Trees::Items?,
      result : Functions::Result,
      context : Functions::Context,
    ) : Array(Trees::Value) | Error
      values = result.value.try { |given| Functions.items(given) } || [] of Trees::Value
      edited = compiled.list.not_nil!.edit(held, values, compiled, context)
      edited.is_a?(Error) ? edited : values
    end

    private def append(node : Trees::Node, attribute_key : String, state : Transforming::RunState) : Nil
      context = state.context(self, node)
      result = compiled.evaluate(context)
      result.error.try { |error| return state.errors << error }

      values = edit_items(node.hold_items(attribute_key), result, context)
      return state.errors << values if values.is_a?(Error)

      state.history.record(node, self, Transforming::Action::Add, Trees::Value.new(values), unchanged: values.empty?)
    end

    private def clear_filtered(
      node : Trees::Node,
      attribute_key : String,
      node_type : Schemas::NodeType,
      attachments : Array(Trees::Attachment),
      state : Transforming::RunState,
    ) : Nil
      each_answered(node, attribute_key, attachments, state) do |attachment|
        node.tried << {attribute_key, attachment}
        existing = node.items(attribute_key).find { |item| item.attachment == attachment }
        next drop_item(node, existing, state) unless compiled.kind.empty?
        unless existing
          next build_on(node, attribute_key, node_type, attachment, state, syntax.value.position, filled: false)
        end

        renew(node, existing, state)
        state.history.record(node, self, Transforming::Action::Add, built: existing)
      end
    end

    private def drop_picked(
      node : Trees::Node,
      attribute_key : String,
      place : Syntax::ContentPlace,
      state : Transforming::RunState,
    ) : Nil
      items = node.values[attribute_key]?.as?(Trees::Items)
      held = items.try(&.as_items) || [] of Trees::Item
      picked = place.picked(held)
      if items && !picked.empty?
        nodes = picked.compact_map { |at| held[at].as?(Trees::Node) }
        items.drop_entries(picked)
        drop(node, nodes, state) unless nodes.empty?
      end

      state.history.record(node, self, Transforming::Action::Remove, unchanged: picked.empty?)
    end

    private def drop_item(node : Trees::Node, existing : Trees::Node?, state : Transforming::RunState) : Nil
      drop(node, [existing], state) if existing
      state.history.record(node, self, Transforming::Action::Remove, unchanged: existing.nil?)
    end

    private def drop(node : Trees::Node, nodes : Enumerable(Trees::Node), state : Transforming::RunState) : Nil
      taken = nodes.to_a.dup
      CrossLinks::Roles.new(node, self, state).release(taken) { state.tree.remove(taken) }
    end
  end
end
