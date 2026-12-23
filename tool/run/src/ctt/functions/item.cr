module Ctt::Functions
  struct Item
    def evaluate(call : Declarations::Value, context : Context) : Result
      context.item.try { |item| Result.of(item) } || Result.new
    end
  end
end
