module Ctt::Functions
  struct Current
    def evaluate(call : Declarations::Value, context : Context) : Result
      at = context.applying.try(&.context) || context
      value = call.args.first? || return Result.new(nodes: [at.node])

      value.evaluate(at)
    end
  end
end
