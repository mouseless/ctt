module Ctt::Functions
  struct Value
    def evaluate(call : Declarations::Value, context : Context) : Result
      result = call.args.first.evaluate(context)
      return result if result.error

      result.entry.try { |entry| return entry[1].raw.nil? ? Result.new : Result.new(entry[1]) }
      Functions.more_than_one(call, result, context).try { |error| return Result.new(error: error) }
      if given = Functions.bare_value(result)
        return Result.new(error: ValueOfError.new(call.args.first.position, Attributes::DataType.shown(given)))
      end

      Result.new(nodes: result.nodes)
    end
  end
end
