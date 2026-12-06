module Ctt::Functions
  struct ToSorted
    def evaluate(call : Declarations::Value, context : Context) : Result
      result = call.args.first.evaluate(context)
      return result if result.error

      unless result.nodes.empty?
        nodes = Sort.new.reordered(result.nodes, call, context)
        return nodes.is_a?(Error) ? Result.new(error: nodes) : Result.new(nodes: nodes)
      end

      given = Functions.listed_value(result) || return Result.new
      values = Sort.new.reordered(Functions.items(given), call, context)
      values.is_a?(Error) ? Result.new(error: values) : Result.new(JSON::Any.new(values))
    end
  end
end
