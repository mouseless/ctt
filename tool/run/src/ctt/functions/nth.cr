module Ctt::Functions
  struct Nth
    def evaluate(call : Declarations::Value, context : Context) : Result
      result = call.args.first.evaluate(context)
      return result if result.error

      at = call.args[1].evaluate(context)
      return at if at.error

      given = at.value || return Result.new
      return Result.new if given.raw.nil?

      whole = given.as_i64? || given.as_f?.try { |number| number.to_i64 if number == number.to_i64 }
      unless whole && whole >= 1
        return Result.new(error: PositionError.new(call.position, call.to_s, given.to_json, context.node))
      end

      index = whole - 1
      return Result.new(nodes: [result.nodes[index]? || return Result.new]) unless result.nodes.empty?

      given = Functions.bare_value(result) || return Result.new
      Result.new(Functions.items(given)[index]?)
    end
  end
end
