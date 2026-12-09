module Ctt::Extensions
  struct ValueSlotDeclaration
    def run(node : Trees::Node, attribute : Attributes::Attribute, state : Transforming::RunState) : Nil
      union = attribute.union || return
      return keep(node, state) if auto && given?(node, attribute)
      return take_items(node, attribute, union, state) if attribute.collection.list?

      union.kind.take_slot(self, node, attribute, state, marked(node, union, state))
    end

    private def marked(
      node : Trees::Node, union : Attributes::UnionType, state : Transforming::RunState,
    ) : Trees::Value?
      return nil if !union.marks_or_values? || values.size > 1 || !syntax.value.kind.call?

      marks(compiled, union, state.placed_context(self, node)).first?
    end

    private def take_items(
      node : Trees::Node, attribute : Attributes::Attribute, union : Attributes::UnionType,
      state : Transforming::RunState,
    ) : Nil
      context = state.placed_context(self, node)
      history = state.history
      history.start_attribute(node, name)
      node.take_slot(attribute.key, slot.not_nil!)
      given = [] of Trees::Value
      values.each do |entry|
        marked = marks(entry, union, context)
        next history.record(node, self, Transforming::Action::Add, slot: true) if marked.empty?

        marked.each { |mark| history.record(node, self, Transforming::Action::Add, mark) }
        given.concat(marked)
      end

      node.edit_attribute(name, given.empty? ? Trees::NONE : Trees::Value.new(given))
    end

    private def marks(
      entry : Declarations::Value, union : Attributes::UnionType, context : Functions::Context,
    ) : Array(Trees::Value)
      result = entry.evaluate(context)
      given = result.value if result.error.nil? && result.nodes.empty?
      given = given || return [] of Trees::Value

      (given.as_a? || [given]).select { |each| union.marked?(each) }
    end

    private def own_slot?(node : Trees::Node, attribute : Attributes::Attribute) : Bool
      true
    end
  end
end
