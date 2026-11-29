module Ctt::Extensions
  struct ChildNodeStep
    EMPTIED = "[]"

    def run(node : Trees::Node, attribute : Attributes::Attribute, state : Transforming::RunState) : Nil
      tree, index, history, errors = state.tree, state.index, state.history, state.errors
      attribute_key = attribute.key
      node_type = tree.schema.node_type(attribute) || return
      values = declaration.values
      return list(node, attribute_key, node_type, state) unless attribute.collection.single?

      if values.size > 1
        return errors << Attributes::TooManyValuesError.new(
          declaration.value.position,
          name,
          values.size,
          node,
        )
      end

      existing = node.child(name)
      cleared = value.try(&.raw.nil?)
      return history.record(node, self, Transforming::Action::Add, unchanged: true) if auto && existing

      attached = node.attachments(attribute_key).try(&.last?) if auto
      return build_on(node, attribute_key, node_type, attached, state) if attached
      return history.record(node, self, Transforming::Action::Remove, unchanged: true) if cleared && !existing

      key = key_text(compiled, node, state)
      return errors << key if key.is_a?(Error)

      at = ChildNodeStep.key_of(declaration.value).try(&.position)
      taken(node, attribute_key, key, at).try { |error| return errors << error }

      if existing && !cleared
        renew(existing, state)
        give_key(existing, key, tree)

        return history.record(node, self, Transforming::Action::Add, built: existing)
      end

      drop([existing], state) if existing

      unmapped = node.attachments(attribute_key).nil? && !node.detached?(attribute_key)
      built = tree.build(node_type, node, attribute_key, filled: auto, attachment: (node.attachment if unmapped)) unless cleared
      built.try { |child| give_key(child, key, tree) }

      history.record(node, self, built ? Transforming::Action::Add : Transforming::Action::Remove, built: built)
    end

    private def give_key(child : Trees::Node, key : String?, tree : Trees::Tree) : Nil
      key = key || return

      tree.give_id(child, key)
    end

    private def renew(child : Trees::Node, state : Transforming::RunState) : Nil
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
      return remove(node, attribute_key, state) if value.list
      return clear(node, attribute_key, state) if value.kind.empty? || value.kind.null?

      values.each do |entry|
        written = ChildNodeStep.key_of(entry)
        computed = written.try(&.kind.call?) || false
        key = computed ? Functions.key?(written.not_nil!, state.context(node)) : written.try(&.text)
        next if computed && key.nil?
        next state.errors << key if key.is_a?(Error)

        if error = taken(node, attribute_key, key, ChildNodeStep.key_of(entry).try(&.position))
          next state.errors << error
        end

        if existing = keyed(node, attribute_key, key)
          renew(existing, state)
          give_key(existing, key, state.tree) if existing.id.generated?
          existing.blocks << entry.position
          built = existing
        else
          built = state.tree.build(node_type, node, attribute_key, entry.position)
          give_key(built, key, state.tree)
        end

        history.record(node, self, Transforming::Action::Add, built: built)
      end
    end

    private def build_on(
      node : Trees::Node, attribute_key : String, node_type : Schemas::NodeType, attachment : Trees::Attachment,
      state : Transforming::RunState,
      block : Position? = nil,
    ) : Nil
      built = state.tree.build(node_type, node, attribute_key, block, filled: true, attachment: attachment)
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
      at = declaration.value.position
      attachments.each do |attachment|
        next if built_from.includes?(attachment)

        if key = attachment.key
          next state.errors << Trees::GeneratedIdError.new(at, node_type.keyword, key) unless node_type.id_attribute_key

          clash = taken(node, attribute_key, key, at)
          next state.errors << clash if clash

          if loaded = keyed(node, attribute_key, key)
            renew(loaded, state)
            loaded.attachment = attachment
            next state.history.record(node, self, Transforming::Action::Add, built: loaded)
          end
        end

        build_on(node, attribute_key, node_type, attachment, state, at)
      end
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
      key = ChildNodeStep.key_of(entry) || return nil
      return key.text unless key.kind.call?

      Functions.key(key, state.context(node))
    end

    private def remove(node : Trees::Node, attribute_key : String, state : Transforming::RunState) : Nil
      context = state.context(self, node)
      taken = node.items(attribute_key) & compiled.evaluate(context).nodes
      drop(taken, state)

      state.history.record(node, self, Transforming::Action::Remove, unchanged: taken.empty?)
    end

    private def clear(node : Trees::Node, attribute_key : String, state : Transforming::RunState) : Nil
      emptied = declaration.value.kind.empty?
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
