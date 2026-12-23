module Ctt::Functions
  abstract struct PickingFunction
    abstract def pick(items : Array(Trees::Item)) : Trees::Item?

    def evaluate(call : Declarations::Value, context : Context) : Result
      result = call.args.first.evaluate(context)
      return result if result.error

      pick(result.listed).try { |item| return Result.of(item) }
      call.args[1]?.try(&.evaluate(context)) || Result.new
    end
  end
end
