module Ctt::Functions
  struct ToSorted
    def evaluate(call : Declarations::Value, context : Context) : Result
      result = call.args.first.evaluate(context)
      return result if result.error

      items = Sort.new.reordered(result.listed, call, context)
      items.is_a?(Error) ? Result.new(error: items) : result.with_items(items)
    end
  end
end
