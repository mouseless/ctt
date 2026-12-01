module Ctt::Functions
  struct Keys
    def evaluate(call : Declarations::Value, context : Context) : Result
      result = call.args.first.evaluate(context)
      return result if result.error
      return Result.new(JSON::Any.new(result.nodes.map { |node| JSON::Any.new(node.id.text) })) unless result.nodes.empty?

      given = Functions.bare_value(result) || return Result.new
      given.as_h?.try { |hash| return Result.new(JSON::Any.new(hash.keys.map { |key| JSON::Any.new(key) })) }

      Result.new(error: KeysOfError.new(call.args.first.position, Attributes::DataType.shown(given)))
    end
  end
end
