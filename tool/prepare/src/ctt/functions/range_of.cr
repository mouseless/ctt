module Ctt::Functions
  struct RangeOf
    def check(call : Declarations::Value, checking : Checking) : Nil
      call.args.each { |argument| Functions.check(argument, checking) }
    end

    def given(call : Declarations::Value, checking : Checking) : Given?
      Given.values([Attributes::NumberType.new.as(Attributes::DataType)], GivenShape::List)
    end

    def arguments : Range(Int32, Int32)
      2..2
    end
  end
end
