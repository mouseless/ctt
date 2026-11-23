require "./picking"

module Ctt::Functions
  struct Last < PickingFunction
    NAME = "last"

    def arguments : Range(Int32, Int32)
      1..1
    end

    def calls : Enumerable(String)
      {Select::NAME, First::NAME, NAME, Attr::NAME, Keys::NAME}
    end

    def check(call : Syntax::Value, checking : Checking) : Nil
      argument = call.args.first
      Functions.unbuilt(call) unless argument.kind.call?

      Functions.check(argument, checking)
    end

    def evaluate(call : Syntax::Value, context : Context) : Result
      result = Functions.evaluate(call.args.first, context)
      return result if result.error
      return Result.new(nodes: result.nodes.last(1)) unless result.nodes.empty?

      Result.new(pick(result.value, &.last?))
    end
  end
end
