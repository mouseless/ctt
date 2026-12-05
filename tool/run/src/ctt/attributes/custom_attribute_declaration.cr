module Ctt::Attributes
  struct CustomAttributeDeclaration
    def run(node : Trees::Node, state : Transforming::RunState) : Nil
      context = state.context(self, node)
      return keep(node, state) if default? && Functions::Var.read(name, context)

      given = if compiled.kind.entry?
                entries(values, context)
              elsif values.size == 1 && compiled.kind.call?
                compiled.evaluate(context)
              else
                Functions::Result.new(Syntax::Value.json(syntax.values))
              end
      given.error.try { |error| return state.errors << error }
      given.nodes.first?.try do |found|
        article = found.node_type.keyword.naming.article

        return state.errors << CustomNodeError.new(compiled.position, syntax.property, article)
      end

      value = given.value || return
      node.set_custom(name, value, state.tree.building_rank)
      state.history.record(node, self, Transforming::Action::Edit, value)
    end

    private def entries(values : Array(Declarations::Value), context : Functions::Context) : Functions::Result
      hash = {} of String => JSON::Any
      values.each do |entry|
        result = entry.evaluate(context)
        return result if result.error

        result.entry.try { |key, value| hash[key] = value }
      end

      Functions::Result.new(JSON::Any.new(hash))
    end
  end
end
