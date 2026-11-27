module Ctt::Functions
  struct Keys
    def check(call : Declarations::Value, checking : Checking) : Nil
      call.args.each do |argument|
        Functions.check(argument, checking)
        given = Functions.given(argument.syntax, checking) || next
        raise KeysOfHashError.new(argument.position, given.shown) unless given.values && given.shape.hash?
      end
    end

    def given(call : Syntax::Value, checking : Checking) : Given?
      Given.text(GivenShape::List)
    end

    def arguments : Range(Int32, Int32)
      1..1
    end
  end
end
