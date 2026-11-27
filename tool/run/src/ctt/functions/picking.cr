module Ctt::Functions
  abstract struct PickingFunction
    abstract def pick(items : Array(T)) forall T

    def evaluate(call : Syntax::Value, context : Context) : Result
      result = Functions.evaluate(call.args.first, context)
      return result if result.error

      pick(result.nodes).try { |node| return Result.new(nodes: [node]) }
      result.value.try(&.as_h?).try { |pairs| pick(pairs.to_a).try { |pair| return Result.new(pair[1], entry: pair) } }

      or_default(picked_value(result.value), call, context)
    end

    private def or_default(value : JSON::Any?, call : Syntax::Value, context : Context) : Result
      return Result.new(value) if value

      call.args[1]?.try { |default| Functions.evaluate(default, context) } || Result.new
    end

    private def picked_value(given : JSON::Any?) : JSON::Any?
      given = given || return nil
      list = given.as_a? || given.as_h?.try(&.values) || return given

      pick(list)
    end
  end
end
