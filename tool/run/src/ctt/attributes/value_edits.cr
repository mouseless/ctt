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
        lacking(reordering, attribute, context) if reordering.is_a?(Functions::Move)

        return unchanged(node, state.history)
      end

      given = reordering.values_or_entries(held, compiled, context)
      return state.errors << given if given.is_a?(Error)
      return unchanged(node, state.history, given) if same_order?(given, held)

      edit(node, attribute.key, given, Transforming::Action::Edit, given, state, held)
    end

    private def same_order?(given : Trees::Value, held : Trees::Value) : Bool
      return false unless given == held

      given.as_h?.try(&.keys) == held.as_h?.try(&.keys)
    end

    private def lacking(move : Functions::Move, attribute : Attribute, context : Functions::Context) : Nil
      empty = Trees::Value.new(attribute.collection.hash? ? {} of String => Trees::Value : [] of Trees::Value)
      move.values_or_entries(empty, compiled, context)
    end

    private def remove_entries(node : Trees::Node, attribute : Attribute, state : Transforming::RunState) : Nil
      held = node[attribute.key]?
      entries = held.try(&.as_h?) || return unchanged(node, state.history)
      kept = entries.reject { |key, _| Functions::Remove.keys?(compiled, key) }
      return unchanged(node, state.history) if kept.size == entries.size

      given = Trees::Value.new(kept)
      edit(node, attribute.key, given, Transforming::Action::Remove, given, state, held)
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
