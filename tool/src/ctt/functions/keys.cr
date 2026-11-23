require "./function"

module Ctt::Functions
  struct Keys < ReadingFunction
    NAME = "keys"

    def arguments : Range(Int32, Int32)
      1..1
    end

    def calls : Enumerable(String)
      {Attr::NAME}
    end

    def check(call : Syntax::Value, checking : Checking) : Nil
      call.args.each do |argument|
        Functions.unbuilt(call) unless argument.kind.call?

        Functions.check(argument, checking)
        given = Functions.given(argument, checking) || next
        raise KeysOfHashError.new(argument.position, given.shown) unless given.values && given.shape.hash?
      end
    end

    def given(call : Syntax::Value, checking : Checking) : Given?
      Given.values([Domain::Schema::TYPE_STRING], GivenShape::List)
    end

    def evaluate(call : Syntax::Value, context : Context) : Result
      result = Functions.evaluate(call.args.first, context)
      return result if result.error

      hash = result.value.try(&.as_h?) || return Result.new

      Result.new(JSON::Any.new(hash.keys.map { |key| JSON::Any.new(key) }))
    end
  end
end
