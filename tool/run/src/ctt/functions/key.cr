module Ctt::Functions
  struct Key
    def evaluate(call : Declarations::Value, context : Context) : Result
      result = call.args.first.evaluate(context)
      return result if result.error

      result.entry.try { |entry| return Result.new(JSON::Any.new(entry[0])) }
      Functions.more_than_one(call, result, context).try { |error| return Result.new(error: error) }
      return Result.new unless result.nodes.size == 1

      Result.new(JSON::Any.new(result.nodes.first.id.text))
    end
  end
end
