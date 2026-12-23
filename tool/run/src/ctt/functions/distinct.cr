module Ctt::Functions
  struct Distinct
    def evaluate(call : Declarations::Value, context : Context) : Result
      result = call.args.first.evaluate(context)
      return result if result.error

      result.with_items(result.listed.uniq(&.given))
    end
  end
end
