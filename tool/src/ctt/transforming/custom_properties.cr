module Ctt::Transforming
  module CustomProperties
    def self.run(step : Step, node : Domain::Node, state : RunState) : Nil
      context = state.context(step, node)
      values = step.declaration.values
      given = if values.first.kind.entry?
                entries(values, context)
              elsif values.size == 1 && values.first.kind.call?
                Functions.evaluate(values.first, context)
              else
                Functions::Result.new(json(values))
              end
      given.error.try { |error| return state.errors << error }

      value = given.value || return
      node.custom[step.name] = value
      state.trace.record(node, step, Change::Edit, value.to_json)
    end

    def self.json(values : Array(Syntax::Value)) : JSON::Any
      return JSON::Any.new([] of JSON::Any) if values.first.kind.empty?
      if values.first.kind.entry?
        pairs = values.to_h { |entry| {entry.args.first.to_json_any.as_s, entry.args.last.to_json_any} }

        return JSON::Any.new(pairs)
      end
      return values.first.to_json_any if values.size == 1

      JSON::Any.new(values.map(&.to_json_any))
    end

    private def self.entries(values : Array(Syntax::Value), context : Functions::Context) : Functions::Result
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
