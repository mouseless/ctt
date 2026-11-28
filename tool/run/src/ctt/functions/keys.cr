module Ctt::Functions
  struct Keys
    def evaluate(call : Declarations::Value, context : Context) : Result
      result = call.args.first.evaluate(context)
      return result if result.error

      hash = result.value.try(&.as_h?) || return Result.new

      Result.new(JSON::Any.new(hash.keys.map { |key| JSON::Any.new(key) }))
    end
  end
end
