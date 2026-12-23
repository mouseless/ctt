module Ctt::Attributes
  struct ValueDeclaration
    private def reorder(
      node : Trees::Node,
      attribute : Attribute,
      reordering : Functions::ReorderingFunction,
      state : Transforming::RunState,
    ) : Nil
      held = node[attribute.key]?
      context = state.context(self, node)
      if held.nil? || held.none?
        reordering.reordered([] of Trees::Item, compiled, context) if reordering.is_a?(Functions::Move)

        return unchanged(node, state.history)
      end

      state.history.start_attribute(node, name)
      moved = reordering.reorder_children(node, attribute.key, compiled, context)
      return state.errors << moved if moved.is_a?(Error)

      given = node[attribute.key]? || held
      return unchanged(node, state.history, given) unless moved

      state.earlier.keep(node, attribute.key) { held }
      state.history.record(node, self, Transforming::Action::Edit, given)
    end

    private def positioned(
      node : Trees::Node,
      attribute : Attribute,
      state : Transforming::RunState,
    ) : Nil
      items = node.values[attribute.key]?.as?(Trees::Items).try(&.all) || return unchanged(node, state.history)
      place = place_at(node, state) || return unchanged(node, state.history)
      kept = place.picked(node.held_attachments(attribute.key))
      return unchanged(node, state.history) if kept.empty? || compiled.auto?

      value = placed_value(node, attribute, state) || return
      values = value.as_a? || [value]
      return state.errors << TooManyValuesError.new(syntax.value.position, name, values.size, node) if values.size > 1

      first = values.first? || Trees::NONE
      kept_items = items.map_with_index do |item, at|
        next item unless kept.includes?(at)

        Trees::Entry.new(first).as(Trees::Item) unless first.none?
      end
      given = Trees::Items.new(kept_items.compact).value(attribute.collection.hash?)
      return unchanged(node, state.history, value) if given == node[attribute.key]?

      action = first.none? ? Transforming::Action::Remove : Transforming::Action::Edit
      edit(node, attribute.key, given, action, value, state)
    end

    private def placed_value(node : Trees::Node, attribute : Attribute, state : Transforming::RunState) : Trees::Value?
      return Trees::NONE if compiled.kind.none?
      return compiled.given_by(self, node, attribute, state) unless compiled.kind.empty?

      empty = empty_item(attribute)
      return empty unless empty.is_a?(Error)

      state.errors << empty
      nil
    end
  end
end
