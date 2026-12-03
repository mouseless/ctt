module Ctt::Functions
  struct Scope
    def evaluate(call : Declarations::Value, context : Context) : Result
      applying = context.applying.try(&.context)
      at(call, applying && applying.selecting ? applying : context.at_top)
    end

    private def at(call : Declarations::Value, at : Context) : Result
      value = call.args.first? || return Result.new(nodes: [at.node])

      value.evaluate(at)
    end
  end
end
