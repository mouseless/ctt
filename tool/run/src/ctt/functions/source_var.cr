module Ctt::Functions
  struct SourceVar
    def evaluate(call : Declarations::Value, context : Context) : Result
      at = context.holder ? context.copy_with(holder: nil, rank: nil) : context

      Var.new.evaluate(call, at)
    end
  end
end
