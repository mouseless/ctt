module Ctt::Transforming
  # A child node, single or a list's item, from both ends: which node type a
  # declaration builds and what values it takes, as the compiler checks it,
  # and what its step does to a node, as the program runs.
  module ChildNodes
    # The node type of the child node a declaration gives, if it gives one, and
    # whether it's a list's item: by the node types its selectors name, or any
    # node type for a selector naming none.
    def self.held(
      schema : Domain::Schema?,
      selectors : SelectorChecker,
      rule : Syntax::Rule,
      declaration : Syntax::Declaration,
    ) : {Domain::NodeType, Bool}?
      schema = schema || return nil
      rule.selectors.each do |selector|
        node_types = selectors.node_type_of(selector).try { |node_type| [node_type] } || schema.node_types.values
        node_types.each do |node_type|
          field = node_type.field(declaration.property) || next
          name = node_type.held(field) || next
          return {schema.node_types[name], node_type.list?(field)}
        end
      end
    end

    # `ui-route: auto;`, `{ ... }`, `empty` or `none;`; a list takes items,
    # `{ ... }, { ... }`, and `remove()` its items' node type. A key,
    # `"main" { ... }` or `"main"` alone, gives a node type declaring an ID
    # its node's.
    def self.check(
      declaration : Syntax::Declaration,
      child : Domain::NodeType,
      list : Bool,
      selectors : SelectorChecker,
    ) : Nil
      value = declaration.value
      if value.kind.call?
        unbuilt = Diagnostics::NotSupportedError.new(value.position, "#{value.text}()")
        function = Functions::LISTS[value.text]? || raise unbuilt
        return function.check(declaration, list ? [child.keyword] : nil, selectors, nodes: true)
      end
      declaration.values.each { |each| check_key(each, child, declaration.property) }
      return if declaration.values.all? { |each| entry?(each, child) }
      return if ValueChecker.auto?(value) || value.kind.null? || value.kind.empty?

      raise TypeMismatchError.new(
        value.position,
        declaration.property,
        [child.keyword],
        Domain::Naming.article(ValueChecker::LITERALS[value.kind]),
      )
    end

    # A block, a key or the node type's name: an entry of its own.
    private def self.entry?(value : Syntax::Value, child : Domain::NodeType) : Bool
      value.kind.block? || value.kind.text? || (value.kind.name? && value.text == child.keyword)
    end

    # A key only on a node type declaring an ID, and a node type's name only
    # its own.
    private def self.check_key(value : Syntax::Value, child : Domain::NodeType, property : String) : Nil
      value.type_name.try do |type|
        next if type.text == child.keyword

        raise TypeMismatchError.new(type.position, property, [child.keyword], Domain::Naming.article(type.text))
      end
      key = key_of(value) || return
      return if child.id_field

      raise GeneratedIdError.new(key.position, child.keyword, key.text)
    end

    # In a single attribute, `auto` builds the node unless it's there, a
    # block or `empty` renews it, a fresh node its declarations then
    # configure, and `none` clears it. In a list, each block adds an item.
    def self.run(
      step : Step,
      node : Domain::Node,
      tree : Domain::Tree,
      index : NodeIndex,
      trace : Trace,
      errors : Array(Error),
    ) : Nil
      field = node.node_type.field(step.name) || return
      node_type = tree.schema.try(&.node_types[node.node_type.held(field) || return]?) || return
      values = step.declaration.values
      return list(step, node, field, node_type, tree, index, trace, errors) if node.node_type.list?(field)

      if values.size > 1
        return errors << TooManyValuesError.new(step.declaration.value.position, step.name, values.size, node)
      end

      existing = node.child(step.name)
      cleared = step.value.try(&.raw.nil?)
      return trace.record(node, step, Output::Explainer::ADDED, unchanged: true) if step.auto && existing
      return trace.record(node, step, Output::Explainer::REMOVED, unchanged: true) if cleared && !existing
      taken(node, field, step.declaration.value).try { |error| return errors << error }

      if existing && !cleared
        renew(existing, tree, index)
        key(existing, step.declaration.value, index)
        return trace.record(node, step, Output::Explainer::ADDED)
      end
      if existing
        tree.remove(existing)
        index.remove(existing)
      end

      # Only `auto` fills in defaults; a block or `empty` gives what it gives.
      built = tree.build(node_type, node, field, filled: step.auto) unless cleared
      built.try do |child|
        index.add(child)
        key(child, step.declaration.value, index)
      end
      trace.record(node, step, built ? Output::Explainer::ADDED : Output::Explainer::REMOVED)
    end

    # A key, `"main" { ... }` or `"main"` alone, gives the node its ID.
    private def self.key(child : Domain::Node, value : Syntax::Value, index : NodeIndex) : Nil
      key = key_of(value) || return
      was = child.given_id_key
      child.give_id(key.text)
      index.rename(child, was)
    end

    # A `{ ... }` on a child node already there drops what the tree held for
    # it, its child nodes too, and keeps what rules gave it, its ID included.
    private def self.renew(child : Domain::Node, tree : Domain::Tree, index : NodeIndex) : Nil
      return if child.built?

      id = child.node_type.id_field
      child.json.select! { |key, _| key == id || child.ruled.includes?(key) }
      child.children.reject(&.built?).each do |held|
        tree.remove(held)
        index.remove(held)
      end
    end

    # `{ ... }, { ... }`: an item per block, each its block's own. `auto`
    # gives a node lacking the list an empty one, and `empty` or `none`
    # takes its items out, `none` the list too, as on any list.
    private def self.list(
      step : Step,
      node : Domain::Node,
      field : String,
      node_type : Domain::NodeType,
      tree : Domain::Tree,
      index : NodeIndex,
      trace : Trace,
      errors : Array(Error),
    ) : Nil
      if step.auto
        return trace.record(node, step, Output::Explainer::ADDED, unchanged: true) if node.json.has_key?(field)

        node.json[field] = JSON::Any.new([] of JSON::Any)
        return trace.record(node, step, Output::Explainer::ADDED, EMPTIED)
      end
      value = step.declaration.value
      return remove(step, node, field, tree, index, trace) if value.kind.call?
      return clear(step, node, field, tree, index, trace) if value.kind.empty? || value.kind.null?

      step.declaration.values.each do |entry|
        if error = taken(node, field, entry)
          next errors << error
        end
        if existing = keyed(node, field, entry)
          renew(existing, tree, index)
          existing.blocks << entry.position
        else
          built = tree.build(node_type, node, field, entry.position)
          index.add(built)
          key(built, entry, index)
        end
        trace.record(node, step, Output::Explainer::ADDED)
      end
    end

    # The item an entry's key names, which it renews.
    private def self.keyed(node : Domain::Node, field : String, entry : Syntax::Value) : Domain::Node?
      key = key_of(entry) || return nil

      node.items(field).find { |item| item.given_id == key.text }
    end

    # An entry's key another attribute's child node holds, as the node's
    # children each have their own ID.
    private def self.taken(node : Domain::Node, field : String, entry : Syntax::Value) : DuplicateIdError?
      key = key_of(entry) || return nil
      holder = node.children.find { |child| child.attribute != field && child.given_id == key.text } || return nil

      DuplicateIdError.new(key.position, Domain::Naming.kebab(field), key.text, Domain::Naming.kebab(holder.attribute.to_s))
    end

    # The key an entry gives, `"new"` alone or before a block.
    private def self.key_of(entry : Syntax::Value) : Syntax::Value?
      entry.kind.text? ? entry : entry.key
    end

    # `remove(select(...))`: the items among the nodes it's given, out of the
    # tree; every other item keeps its number, and so its ID.
    private def self.remove(
      step : Step,
      node : Domain::Node,
      field : String,
      tree : Domain::Tree,
      index : NodeIndex,
      trace : Trace,
    ) : Nil
      taken = node.items(field) & Functions::Remove.new.nodes(step.declaration.value, node, step.rule.ampersand(node))
      taken.each do |item|
        tree.remove(item)
        index.remove(item)
      end

      trace.record(node, step, Output::Explainer::REMOVED, unchanged: taken.empty?)
    end

    # The value `empty` leaves a list, as inspect reads it.
    EMPTIED = "[]"

    # `empty` or `none` on a list: its items out of the tree; on a list
    # already empty, or none at all for `none`, it changes nothing.
    private def self.clear(
      step : Step,
      node : Domain::Node,
      field : String,
      tree : Domain::Tree,
      index : NodeIndex,
      trace : Trace,
    ) : Nil
      emptied = step.declaration.value.kind.empty?
      held = node.json[field]?.try(&.as_a?)
      unchanged = emptied ? held.try(&.empty?) == true : held.nil?
      unless unchanged
        node.items(field).each do |item|
          tree.remove(item)
          index.remove(item)
        end
        node.restart_numbers(field)
        emptied ? (node.json[field] = JSON::Any.new([] of JSON::Any)) : node.json.delete(field)
      end

      trace.record(node, step, Output::Explainer::REMOVED, emptied ? EMPTIED : "null", unchanged: unchanged)
    end
  end
end
