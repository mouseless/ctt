module Ctt::Functions
  struct Distinct
    def evaluate(call : Declarations::Value, context : Context) : Result
      result = call.args.first.evaluate(context)
      return result if result.error
      return Result.new(nodes: result.nodes.uniq) unless result.nodes.empty?

      given = Functions.bare_value(result) || return Result.new
      Result.new(JSON::Any.new((given.as_a? || [given]).uniq))
    end
  end
end
