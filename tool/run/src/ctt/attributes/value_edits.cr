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
        reordering.reordered([] of Functions::Listed, compiled, context) if reordering.is_a?(Functions::Move)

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
      held = node[attribute.key]?
      items = held.try(&.as_a?) || return unchanged(node, state.history)
      attached = node.held(attribute.key).map_with_index { |item, at| item.attached_as(node, attribute.key, at) }
      kept = (place_at(node, state) || return unchanged(node, state.history)).picked(attached)
      return unchanged(node, state.history) if kept.empty? || compiled.auto?

      value = placed_value(node, attribute, state) || return
      values = value.as_a? || [value]
      return state.errors << TooManyValuesError.new(syntax.value.position, name, values.size, node) if values.size > 1

      given = items.dup
      if (first = values.first?) && !first.none?
        kept.each { |at| given[at] = first }
      else
        given = items.each_with_index.reject { |_, at| kept.includes?(at) }.map(&.[0]).to_a
      end
      return unchanged(node, state.history, value) if given == items

      edit(node, attribute.key, Trees::Value.new(given), Transforming::Action::Edit, value, state, held)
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
