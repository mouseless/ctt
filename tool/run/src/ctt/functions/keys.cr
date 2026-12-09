module Ctt::Functions
  struct Keys
    def evaluate(call : Declarations::Value, context : Context) : Result
      result = call.args.first.evaluate(context)
      return result if result.error
      result.items.try { |items| return key_list(items.compact_map { |item| key_of(item) }) }
      return key_list(result.nodes.map(&.id.text)) unless result.nodes.empty?

      given = Functions.bare_value(result) || return Result.new
      given.as_h?.try { |hash| return key_list(hash.keys) }

      Result.new(error: KeysOfError.new(call.args.first.position, Attributes::DataType.shown(given)))
    end

    private def key_of(item : Listed) : String?
      case item
      in Trees::Node  then item.id.text
      in Entry        then item[0]
      in Trees::Value then nil
      end
    end

    private def key_list(keys : Array(String)) : Result
      Result.new(Trees::Value.new(keys.map { |key| Trees::Value.new(key) }))
    end
  end
end
