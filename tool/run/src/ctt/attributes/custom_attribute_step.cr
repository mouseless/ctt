module Ctt::Attributes
  struct CustomAttributeStep
    def run(node : Trees::Node, state : Transforming::RunState) : Nil
      context = state.context(self, node)
      given = if compiled.kind.entry?
                entries(values, context)
              elsif values.size == 1 && compiled.kind.call?
                compiled.evaluate(context)
              else
                Functions::Result.new(Syntax::Value.json(declaration.values))
              end
      given.error.try { |error| return state.errors << error }

      value = given.value || return
      node.custom[name] = value
      state.history.record(node, self, Transforming::Action::Edit, value.to_json)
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
