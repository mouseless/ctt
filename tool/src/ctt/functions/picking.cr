require "./function"

module Ctt::Functions
  abstract struct PickingFunction < ReadingFunction
    abstract def pick(items : Array(T)) forall T

    def arguments : Range(Int32, Int32)
      1..2
    end

    def check(call : Declarations::Value, checking : Checking) : Nil
      call.args.each { |argument| Functions.check(argument, checking) }
    end

    def given(call : Syntax::Value, checking : Checking) : Given?
      given = Functions.given(call.args.first, checking) || return nil
      return given unless given.only_values?

      default = call.args[1]?.try { |argument| Functions.given(argument, checking) unless argument.kind.null? }
      return default if default.try(&.reaches_nodes?)

      types = (given.values || [] of Attributes::DataType) + (default.try(&.values) || [] of Attributes::DataType)

      Given.values(types.uniq, given.shape.entry? ? GivenShape::Entry : GivenShape::Value)
    end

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
