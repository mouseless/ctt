module Ctt::Functions
  struct Nth
    def evaluate(call : Declarations::Value, context : Context) : Result
      result = call.args.first.evaluate(context)
      return result if result.error

      at = call.args[1].evaluate(context)
      return at if at.error

      index = (at.value.try(&.as_i64?) || return Result.new) - 1
      return Result.new if index < 0
      return Result.new(nodes: [result.nodes[index]? || return Result.new]) unless result.nodes.empty?

      given = Functions.bare_value(result) || return Result.new
      Result.new((given.as_a? || [given])[index]?)
    end
  end
end
