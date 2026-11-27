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
      return build_on_source(node, attribute_key, node_type, attached, state) if attached
      return history.record(node, self, Transforming::Action::Remove, unchanged: true) if cleared && !existing

      key = key_text(declaration.value, node, state)
      return errors << key if key.is_a?(Error)

      taken(node, attribute_key, declaration.value, key).try { |error| return errors << error }

      if existing && !cleared
        renew(existing, state)
        give_key(existing, key, index)

        return history.record(node, self, Transforming::Action::Add, built: existing)
      end

      drop([existing], state) if existing

      built = tree.build(node_type, node, attribute_key, filled: auto) unless cleared
      built.try do |child|
        index.add(child)
        give_key(child, key, index)
      end

      history.record(node, self, built ? Transforming::Action::Add : Transforming::Action::Remove, built: built)
    end

    private def give_key(child : Trees::Node, key : String?, index : Transforming::NodeIndex) : Nil
      key = key || return
      was = Transforming::NodeIndex.name_key(child)
      child.give_id(key)
      index.rename(child, was)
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

        node.json[attribute_key] = JSON::Any.new([] of JSON::Any)

        return history.record(node, self, Transforming::Action::Add, EMPTIED)
      end

      value = declaration.value
      return remove(node, attribute_key, state) if Functions.list(value)
      return clear(node, attribute_key, state) if value.kind.empty? || value.kind.null?

      declaration.values.each do |entry|
        written = ChildNodeStep.key_of(entry)
        computed = written.try(&.kind.call?) || false
        key = computed ? Functions.key?(written.not_nil!, state.context(node)) : written.try(&.text)
        next if computed && key.nil?
        next state.errors << key if key.is_a?(Error)

        if error = taken(node, attribute_key, entry, key)
          next state.errors << error
        end

        if existing = keyed(node, attribute_key, key)
          renew(existing, state)
          existing.blocks << entry.position
          built = existing
        else
          built = state.tree.build(node_type, node, attribute_key, entry.position)
          state.index.add(built)
          give_key(built, key, state.index)
        end

        history.record(node, self, Transforming::Action::Add, built: built)
      end
    end

    private def build_on_source(
      node : Trees::Node, attribute_key : String, node_type : Schemas::NodeType, source : Trees::Node,
      state : Transforming::RunState,
      block : Position? = nil,
    ) : Nil
      built = state.tree.build(node_type, node, attribute_key, block, filled: true)
      built.attached_source = source
      state.index.add(built)
      state.history.record(node, self, Transforming::Action::Add, built: built)
    end

    private def build_attached(
      node : Trees::Node,
      attribute_key : String,
      node_type : Schemas::NodeType,
      sources : Array(Trees::Node),
      state : Transforming::RunState,
    ) : Nil
      built_from = node.items(attribute_key).compact_map(&.attached_source).to_set
      sources.each do |source|
        next if built_from.includes?(source)

        build_on_source(node, attribute_key, node_type, source, state, declaration.value.position)
      end
    end

    private def keyed(node : Trees::Node, attribute_key : String, key : String?) : Trees::Node?
      key = key || return nil

      node.items(attribute_key).find { |item| item.given_id == key }
    end

    private def taken(
      node : Trees::Node,
      attribute_key : String,
      entry : Syntax::Value,
      key : String?,
    ) : Trees::DuplicateIdError?
      key = key || return nil
      holder = node.children.find { |child| child.attribute != attribute_key && child.given_id == key } || return nil

      holding = holder.attribute.to_s.naming.kebab
      name = attribute_key.naming.kebab
      Trees::DuplicateIdError.new(ChildNodeStep.key_of(entry).not_nil!.position, name, key, holding)
    end

    private def key_text(
      entry : Syntax::Value,
      node : Trees::Node,
      state : Transforming::RunState,
    ) : String | Error | Nil
      key = ChildNodeStep.key_of(entry) || return nil
      return key.text unless key.kind.call?

      Functions.key(key, state.context(node))
    end

    private def remove(node : Trees::Node, attribute_key : String, state : Transforming::RunState) : Nil
      context = state.context(self, node)
      taken = node.items(attribute_key) & Functions.evaluate(declaration.value, context).nodes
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
        emptied ? (node.json[attribute_key] = JSON::Any.new([] of JSON::Any)) : node.json.delete(attribute_key)
      end

      state.history.record(node, self, Transforming::Action::Remove, emptied ? EMPTIED : "null", unchanged: unchanged)
    end

    private def drop(nodes : Enumerable(Trees::Node), state : Transforming::RunState) : Nil
      taken = nodes.to_a.dup
      state.tree.remove(taken)
      taken.each { |node| state.index.remove(node) }
    end
  end
end
