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
      part : Syntax::PseudoNode,
      state : Transforming::RunState,
    ) : Nil
      held = node[attribute.key]?
      items = held.try(&.as_a?) || return unchanged(node, state.history)
      kept = Selectors::PositionSelector.kept(part.simple_selectors, items.size)
      return unchanged(node, state.history) if kept.empty? || compiled.auto?

      value = compiled.kind.none? ? Trees::NONE : compiled.given_by(self, node, attribute, state) || return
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
  end
end
