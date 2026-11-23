module Ctt::Transforming
  module ChildNodes
    def self.held(
      schema : Domain::Schema?,
      selectors : SelectorChecker,
      rule : Syntax::Rule,
      declaration : Syntax::Declaration,
    ) : {Domain::NodeType, Bool}?
      schema = schema || return nil
      selectors.given_on(rule) do |node_type|
        field = node_type.field(declaration.property) || next
        child = schema.held(node_type, field) || next

        {child, node_type.list?(field)}
      end
    end

    def self.check(
      declaration : Syntax::Declaration,
      child : Domain::NodeType,
      list : Bool,
      selectors : SelectorChecker,
    ) : Nil
      value = declaration.value
      checking = Functions::Checking.new(nil, selectors)
      if Functions.reading?(value)
        Functions.check(value, checking)

        return Takes.check_child_nodes(declaration, value, child, Functions.given(value, checking))
      end

      if value.kind.call?
        function = Functions.checked_list(value) || Functions.unbuilt(value)

        return function.check(declaration, list ? [child.keyword] : nil, checking, nodes: true)
      end

      declaration.values.each { |each| check_key(each, child, declaration.property) }
      return if declaration.values.all? { |each| entry?(each, child) }
      return if ValueChecker.auto?(value) || value.kind.null? || value.kind.empty?

      raise TypeMismatchError.new(value.position, declaration.property, [child.keyword], ValueChecker.describe(value))
    end

    private def self.entry?(value : Syntax::Value, child : Domain::NodeType) : Bool
      return value.type_name.try(&.text) == child.keyword if value.kind.entry?

      value.kind.block? || value.kind.text? || (value.kind.name? && value.text == child.keyword)
    end

    private def self.check_key(value : Syntax::Value, child : Domain::NodeType, property : String) : Nil
      value.type_name.try do |type|
        next if type.text == child.keyword

        raise TypeMismatchError.new(type.position, property, [child.keyword], Domain::Naming.article(type.text))
      end

      key = key_of(value) || return
      return if child.id_field

      raise GeneratedIdError.new(key.position, child.keyword, key.text)
    end

    def self.run(step : Step, node : Domain::Node, state : RunState) : Nil
      tree, index, trace, errors = state.tree, state.index, state.trace, state.errors
      field = node.node_type.field(step.name) || return
      node_type = tree.schema.try(&.held(node.node_type, field)) || return
      values = step.declaration.values
      return list(step, node, field, node_type, state) if node.node_type.list?(field)

      if values.size > 1
        return errors << TooManyValuesError.new(step.declaration.value.position, step.name, values.size, node)
      end

      existing = node.child(step.name)
      cleared = step.value.try(&.raw.nil?)
      return trace.record(node, step, Output::Explainer::VERB_ADDED, unchanged: true) if step.auto && existing
      return trace.record(node, step, Output::Explainer::VERB_REMOVED, unchanged: true) if cleared && !existing
      key = key_text(step.declaration.value, node, state)
      return errors << key if key.is_a?(Error)

      taken(node, field, step.declaration.value, key).try { |error| return errors << error }

      if existing && !cleared
        renew(existing, state)
        give_key(existing, key, index)

        return trace.record(node, step, Output::Explainer::VERB_ADDED)
      end

      drop([existing], state) if existing

      built = tree.build(node_type, node, field, filled: step.auto) unless cleared
      built.try do |child|
        index.add(child)
        give_key(child, key, index)
      end

      trace.record(node, step, built ? Output::Explainer::VERB_ADDED : Output::Explainer::VERB_REMOVED)
    end

    private def self.give_key(child : Domain::Node, key : String?, index : NodeIndex) : Nil
      key = key || return
      was = child.given_id_key
      child.give_id(key)
      index.rename(child, was)
    end

    private def self.renew(child : Domain::Node, state : RunState) : Nil
      return if child.built?

      id = child.node_type.id_field
      child.json.select! { |key, _| key == id || child.ruled.includes?(key) }
      drop(child.children.reject(&.built?), state)
    end

    private def self.list(
      step : Step,
      node : Domain::Node,
      field : String,
      node_type : Domain::NodeType,
      state : RunState,
    ) : Nil
      trace = state.trace
      if step.auto
        return trace.record(node, step, Output::Explainer::VERB_ADDED, unchanged: true) if node.json.has_key?(field)

        node.json[field] = JSON::Any.new([] of JSON::Any)

        return trace.record(node, step, Output::Explainer::VERB_ADDED, EMPTIED)
      end

      value = step.declaration.value
      return remove(step, node, field, state) if value.kind.call?
      return clear(step, node, field, state) if value.kind.empty? || value.kind.null?

      step.declaration.values.each do |entry|
        key = key_text(entry, node, state)
        next state.errors << key if key.is_a?(Error)

        if error = taken(node, field, entry, key)
          next state.errors << error
        end

        if existing = keyed(node, field, key)
          renew(existing, state)
          existing.blocks << entry.position
        else
          built = state.tree.build(node_type, node, field, entry.position)
          state.index.add(built)
          give_key(built, key, state.index)
        end

        trace.record(node, step, Output::Explainer::VERB_ADDED)
      end
    end

    private def self.keyed(node : Domain::Node, field : String, key : String?) : Domain::Node?
      key = key || return nil

      node.items(field).find { |item| item.given_id == key }
    end

    private def self.taken(
      node : Domain::Node,
      field : String,
      entry : Syntax::Value,
      key : String?,
    ) : DuplicateIdError?
      key = key || return nil
      holder = node.children.find { |child| child.attribute != field && child.given_id == key } || return nil

      holding = Domain::Naming.kebab(holder.attribute.to_s)
      DuplicateIdError.new(key_of(entry).not_nil!.position, Domain::Naming.kebab(field), key, holding)
    end

    private def self.key_text(entry : Syntax::Value, node : Domain::Node, state : RunState) : String | Error | Nil
      key = key_of(entry) || return nil
      return key.text unless key.kind.call?

      Functions.key(key, Functions::Context.new(node, node, state.earlier))
    end

    private def self.key_of(entry : Syntax::Value) : Syntax::Value?
      entry.kind.text? ? entry : entry.key
    end

    private def self.remove(step : Step, node : Domain::Node, field : String, state : RunState) : Nil
      context = Functions::Context.new(node, step.rule.ampersand(node), state.earlier)
      taken = node.items(field) & Functions.evaluate(step.declaration.value, context).nodes
      drop(taken, state)

      state.trace.record(node, step, Output::Explainer::VERB_REMOVED, unchanged: taken.empty?)
    end

    EMPTIED = "[]"

    private def self.clear(step : Step, node : Domain::Node, field : String, state : RunState) : Nil
      emptied = step.declaration.value.kind.empty?
      held = node.json[field]?.try(&.as_a?)
      unchanged = emptied ? held.try(&.empty?) == true : held.nil?
      unless unchanged
        drop(node.items(field), state)
        node.restart_numbers(field)
        emptied ? (node.json[field] = JSON::Any.new([] of JSON::Any)) : node.json.delete(field)
      end

      state.trace.record(node, step, Output::Explainer::VERB_REMOVED, emptied ? EMPTIED : "null", unchanged: unchanged)
    end

    private def self.drop(nodes : Enumerable(Domain::Node), state : RunState) : Nil
      taken = nodes.to_a
      state.tree.remove(taken)
      taken.each { |node| state.index.remove(node) }
    end
  end
end
