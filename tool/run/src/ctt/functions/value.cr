module Ctt::Functions
  struct Value
    def evaluate(call : Declarations::Value, context : Context) : Result
      result = call.args.first.evaluate(context)
      return result if result.error

      result.entry.try { |entry| return Result.new(entry[1]) }
      Functions.more_than_one(call, result, context).try { |error| return Result.new(error: error) }

      Result.new(nodes: result.nodes)
    end
  end
end
