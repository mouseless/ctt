module Ctt::Functions
  struct RangeOf
    def evaluate(call : Declarations::Value, context : Context) : Result
      ends = call.args.map do |argument|
        given = argument.item(call, context) || return Result.new
        return Result.new(error: given) if given.is_a?(Error)

        given.whole || return Result.new(
          error: RangeError.new(call.position, call.to_s, given.written, context.node)
        )
      end

      Result.new((ends[0]..ends[1]).map { |number| Trees::Value.new(number) })
    end
  end
end
