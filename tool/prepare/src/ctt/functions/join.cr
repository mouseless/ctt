module Ctt::Functions
  struct Join
    def check(call : Declarations::Value, checking : Checking) : Nil
      Functions.check_texts(call, call.args, checking)
    end

    def given(call : Declarations::Value, checking : Checking) : Given?
      Given.text
    end

    def arguments : Range(Int32, Int32)
      1..2
    end
  end
end
