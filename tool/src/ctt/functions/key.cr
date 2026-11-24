require "./function"

module Ctt::Functions
  struct Key < ReadingFunction
    NAME = "key"

    def arguments : Range(Int32, Int32)
      1..1
    end

    def check(call : Declarations::Value, checking : Checking) : Nil
      argument = call.args.first
      shown = argument.describe unless argument.kind.call?
      raise KeyOfError.new(argument.position, shown) if shown

      Functions.check(argument, checking)
      given = Functions.given(argument.syntax, checking) || return
      return if given.shape.entry? || given.reaches_nodes?

      raise KeyOfError.new(argument.position, given.shown)
    end

    def given(call : Syntax::Value, checking : Checking) : Given?
      Given.text
    end

    def evaluate(call : Syntax::Value, context : Context) : Result
      result = Functions.evaluate(call.args.first, context)
      return result if result.error

      result.entry.try { |entry| return Result.new(JSON::Any.new(entry[0])) }
      return Result.new unless result.nodes.size == 1

      Result.new(JSON::Any.new(result.nodes.first.id.text))
    end
  end
end
