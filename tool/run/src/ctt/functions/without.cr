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
        left.value.try { |value| values.concat(value.as_a? || [value]) }
      end
      return Result.new(nodes: result.nodes - nodes) unless result.nodes.empty?

      list = Functions.bare_value(result) || return Result.new
      Result.new(JSON::Any.new((list.as_a? || [list]) - values))
    end
  end
end
