module Ctt::Functions
  struct Value
    def evaluate(call : Syntax::Value, context : Context) : Result
      result = Functions.evaluate(call.args.first, context)
      return result if result.error

      result.entry.try { |entry| return Result.new(entry[1]) }

      Result.new(nodes: result.nodes)
    end
  end
end
