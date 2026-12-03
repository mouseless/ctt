module Ctt::Functions
  struct Item
    def check(call : Declarations::Value, checking : Checking) : Nil
      checking.item || raise ItemOutsideError.new(call.position)
    end

    def given(call : Declarations::Value, checking : Checking) : Given?
      checking.item
    end

    def arguments : Range(Int32, Int32)
      0..0
    end
  end
end
