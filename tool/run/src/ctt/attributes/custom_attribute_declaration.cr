module Ctt::Attributes
  struct CustomAttributeDeclaration
    def run(node : Trees::Node, state : Transforming::RunState) : Nil
      context = state.context(self, node)
      return keep(node, state) if default? && Functions::Var.read(name, context)

      given = if compiled.kind.entry?
                entries(values, context)
              elsif values.size == 1 && (list = compiled.list)
                changed(list, context)
              elsif values.size == 1 && compiled.kind.call?
                compiled.evaluate(context)
              else
                Functions::Result.new(Syntax::Value.combined(syntax.values))
              end
      given.error.try { |error| return state.errors << error }
      given.nodes.first?.try do |found|
        article = found.node_type.keyword.naming.article

        return state.errors << CustomNodeError.new(compiled.position, syntax.property, article)
      end

      value = given.value || return
      node.set_custom(name, value, state.tree.building_rank, kind(given))
      state.history.record(node, self, Transforming::Action::Edit, value)
    end

    private def kind(given : Functions::Result) : Trees::CustomKind?
      return Trees::CustomKind::Json if values.any?(&.kind.json?)

      Trees::CustomKind::Text if given.text || values.all?(&.kind.text?)
    end

    private def changed(list : Functions::ListFunction, context : Functions::Context) : Functions::Result
      given = compiled.evaluate(context)
      return given if given.error || !given.nodes.empty?

      held = Functions::Var.read(name, context).try { |value| Functions.items(value) }
      listed = given.value.try { |value| Functions.items(value) } || [] of Trees::Value

      Functions::Result.new(list.apply(held, listed).try { |applied| Trees::Value.new(applied) })
    end

    private def entries(values : Array(Declarations::Value), context : Functions::Context) : Functions::Result
      hash = {} of String => Trees::Value
      values.each do |entry|
        result = entry.evaluate(context)
        return result if result.error

        result.entry.try { |key, value| hash[key] = value unless value.none? }
      end

      Functions::Result.new(hash)
    end
  end
end
