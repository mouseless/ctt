module Ctt::Functions
  struct Item
    def evaluate(call : Declarations::Value, context : Context) : Result
      case item = context.item
      in Trees::Node  then Result.new(nodes: [item])
      in Trees::Value then Result.new(item)
      in Entry        then Result.new(item[1], entry: item)
      in Nil          then Result.new
      end
    end
  end
end
