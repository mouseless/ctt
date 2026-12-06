module Ctt::Functions
  struct Without
    def evaluate(call : Declarations::Value, context : Context) : Result
      given, *rest = call.args
      result = given.evaluate(context)
      return result if result.error

      nodes = [] of Trees::Node
      values = [] of JSON::Any
      rest.each do |argument|
        left = argument.evaluate(context)
        return left if left.error

        nodes.concat(left.nodes)
        left.value.try { |value| values.concat(Functions.items(value)) }
      end
      return Result.new(nodes: result.nodes - nodes) unless result.nodes.empty?

      list = Functions.listed_value(result) || return Result.new
      Result.new(JSON::Any.new(Functions.items(list) - values))
    end
  end
end
