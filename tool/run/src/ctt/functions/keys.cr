module Ctt::Functions
  struct Keys
    def evaluate(call : Declarations::Value, context : Context) : Result
      result = call.args.first.evaluate(context)
      return result if result.error
      return key_list(result.nodes.map(&.id.text)) unless result.nodes.empty?

      given = Functions.bare_value(result) || return Result.new
      given.as_h?.try { |hash| return key_list(hash.keys) }

      Result.new(error: KeysOfError.new(call.args.first.position, Attributes::DataType.shown(given)))
    end

    private def key_list(keys : Array(String)) : Result
      Result.new(Trees::Value.new(keys.map { |key| Trees::Value.new(key) }))
    end
  end
end
