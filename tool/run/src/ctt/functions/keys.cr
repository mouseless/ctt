module Ctt::Functions
  struct Keys
    def evaluate(call : Declarations::Value, context : Context) : Result
      result = call.args.first.evaluate(context)
      return result if result.error

      keys = result.listed.compact_map(&.key_text)
      return Result.new(keys.map { |key| Trees::Value.new(key) }) unless keys.empty?

      given = result.bare_value || return Result.new
      return Result.new([] of Trees::Value) if given.as_h?

      Result.new(error: KeysOfError.new(call.args.first.position, Attributes::DataType.shown(given)))
    end
  end
end
