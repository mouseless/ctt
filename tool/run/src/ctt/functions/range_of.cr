module Ctt::Functions
  struct RangeOf
    def evaluate(call : Declarations::Value, context : Context) : Result
      ends = call.args.map do |argument|
        result = argument.evaluate(context)
        return result if result.error

        given = Functions.bare_value(result) || return Result.new
        Functions.whole(given) || return Result.new(
          error: RangeError.new(call.position, call.to_s, given.to_json, context.node)
        )
      end

      Result.new((ends[0]..ends[1]).map { |number| Trees::Value.new(number) })
    end
  end
end
