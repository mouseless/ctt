require "./function"

module Ctt::Functions
  struct Key < ReadingFunction
    NAME = "key"

    def arguments : Range(Int32, Int32)
      1..1
    end

    def calls : Enumerable(String)
      {Content::NAME, Attr::NAME, Select::NAME, First::NAME, Last::NAME}
    end

    def check(call : Syntax::Value, checking : Checking) : Nil
      argument = call.args.first
      shown = Transforming::ValueChecker.describe(argument) unless argument.kind.call?
      raise KeyOfError.new(argument.position, shown) if shown

      Functions.check(argument, checking)
      given = Functions.given(argument, checking) || return
      return if given.shape.entry? || given.reaches_nodes?

      raise KeyOfError.new(argument.position, given.shown)
    end

    def given(call : Syntax::Value, checking : Checking) : Given?
      Given.values([Domain::Schema::TYPE_STRING])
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
