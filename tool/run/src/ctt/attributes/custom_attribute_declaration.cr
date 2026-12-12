module Ctt::Attributes
  struct CustomAttributeDeclaration
    def sets_custom? : Bool
      true
    end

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
      node.set_custom(name, value, state.tree.building_rank, text?(given))
      state.history.record(node, self, Transforming::Action::Edit, value)
    end

    private def text?(given : Functions::Result) : Bool
      given.text || values.all?(&.kind.text?)
    end

    private def changed(list : Functions::ListFunction, context : Functions::Context) : Functions::Result
      given = compiled.evaluate(context)
      return given if given.error || !given.nodes.empty?

      held = Functions::Var.read(name, context).try do |value|
        Trees::Items.of(Trees::Value.new(Functions.items(value)))
      end
      listed = given.value.try { |value| Functions.items(value) } || [] of Trees::Value

      edited = list.edit(held, listed, compiled, context)
      return Functions::Result.new(error: edited) if edited.is_a?(Error)

      Functions::Result.new(edited.try(&.value(false)))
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
