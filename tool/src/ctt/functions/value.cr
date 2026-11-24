require "./function"

module Ctt::Functions
  struct Value < ReadingFunction
    NAME = "value"

    def arguments : Range(Int32, Int32)
      1..1
    end

    def check(call : Declarations::Value, checking : Checking) : Nil
      argument = call.args.first
      shown = argument.describe unless argument.kind.call?
      raise ValueOfError.new(argument.position, shown) if shown

      Functions.check(argument, checking)
      given = Functions.given(argument.syntax, checking) || return
      return if given.shape.entry? || given.reaches_nodes?

      raise ValueOfError.new(argument.position, given.shown)
    end

    def given(call : Syntax::Value, checking : Checking) : Given?
      given = Functions.given(call.args.first, checking) || return nil
      return given if given.reaches_nodes?

      Given.values(given.values || [] of Attributes::DataType)
    end

    def evaluate(call : Syntax::Value, context : Context) : Result
      result = Functions.evaluate(call.args.first, context)
      return result if result.error

      result.entry.try { |entry| return Result.new(entry[1]) }

      Result.new(nodes: result.nodes)
    end
  end
end
