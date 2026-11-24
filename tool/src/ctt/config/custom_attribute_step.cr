require "../declarations/step"

module Ctt::Config
  struct CustomAttributeStep < Declarations::Step
    def custom_attribute? : Bool
      true
    end

    def run(node : Trees::Node, state : Transforming::RunState) : Nil
      context = state.context(self, node)
      values = declaration.values
      given = if values.first.kind.entry?
                entries(values, context)
              elsif values.size == 1 && values.first.kind.call?
                Functions.evaluate(values.first, context)
              else
                Functions::Result.new(Syntax::Value.json(values))
              end
      given.error.try { |error| return state.errors << error }

      value = given.value || return
      node.custom[name] = value
      state.history.record(node, self, Transforming::Action::Edit, value.to_json)
    end

    private def entries(values : Array(Syntax::Value), context : Functions::Context) : Functions::Result
      hash = {} of String => JSON::Any
      values.each do |entry|
        key = Functions.key(entry.args.first, context)
        return Functions::Result.new(error: key) if key.is_a?(Error)

        result = Functions.evaluate(entry.args.last, context)
        return result if result.error

        result.value.try { |value| hash[key] = value }
      end

      Functions::Result.new(JSON::Any.new(hash))
    end
  end
end
