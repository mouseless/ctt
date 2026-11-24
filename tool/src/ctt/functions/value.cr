require "./function"

module Ctt::Functions
  struct Value < ReadingFunction
    NAME = "value"

    def arguments : Range(Int32, Int32)
      1..1
    end

    def calls : Enumerable(String)
      {Content::NAME, Attr::NAME, Select::NAME, First::NAME, Last::NAME}
    end

    def check(call : Syntax::Value, checking : Checking) : Nil
      argument = call.args.first
      shown = Transforming::ValueChecker.describe(argument) unless argument.kind.call?
      raise ValueOfError.new(argument.position, shown) if shown

      Functions.check(argument, checking)
      given = Functions.given(argument, checking) || return
      return if given.shape.entry? || given.reaches_nodes?

      raise ValueOfError.new(argument.position, given.shown)
    end

    def given(call : Syntax::Value, checking : Checking) : Given?
      given = Functions.given(call.args.first, checking) || return nil
      return given if given.reaches_nodes?

      Given.values(given.values || [] of String)
    end

    def evaluate(call : Syntax::Value, context : Context) : Result
      result = Functions.evaluate(call.args.first, context)
      return result if result.error

      result.entry.try { |entry| return Result.new(entry[1]) }

      Result.new(nodes: result.nodes)
    end
  end
end
