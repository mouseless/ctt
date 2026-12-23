module Ctt::Functions
  struct RangeOf
    def given(call : Declarations::Value, checking : Checking) : Given?
      Given.values([Attributes::NumberType.new.as(Attributes::DataType)], GivenShape::List)
    end

    def arguments : Range(Int32, Int32)
      2..2
    end
  end
end
