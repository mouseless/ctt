require "./picking"

module Ctt::Functions
  struct First < PickingFunction
    NAME = "first"

    def arguments : Range(Int32, Int32)
      1..2
    end

    def calls : Enumerable(String)
      {Select::NAME, NAME, Last::NAME, Attr::NAME, Keys::NAME}
    end

    def check(call : Syntax::Value, checking : Checking) : Nil
      call.args.each do |argument|
        Functions.unbuilt(call) unless argument.kind.call?

        Functions.check(argument, checking)
      end
    end

    def evaluate(call : Syntax::Value, context : Context) : Result
      result = Functions.evaluate(call.args.first, context)
      return result if result.error

      found = result.nodes.first(1)
      return Result.new(nodes: found) unless found.empty?

      value = pick(result.value, &.first?)
      return Result.new(value) if value

      call.args[1]?.try { |default| Functions.evaluate(default, context) } || Result.new
    end
  end
end
