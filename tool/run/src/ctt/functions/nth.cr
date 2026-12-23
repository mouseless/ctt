module Ctt::Functions
  struct Nth
    def evaluate(call : Declarations::Value, context : Context) : Result
      result = call.args.first.evaluate(context)
      return result if result.error

      at = call.args[1].item(call, context) || return Result.new
      return Result.new(error: at) if at.is_a?(Error)

      whole = at.whole
      unless whole && whole >= 1
        return Result.new(error: PositionError.new(call.position, call.to_s, at.written, context.node))
      end

      result.listed[whole - 1]?.try { |item| Result.of(item) } || Result.new
    end
  end
end
