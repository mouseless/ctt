module Ctt::Functions
  struct Distinct
    def check(call : Declarations::Value, checking : Checking) : Nil
      call.args.each { |argument| Functions.check(argument, checking) }
    end

    def given(call : Declarations::Value, checking : Checking) : Given?
      call.args.first.given(checking)
    end

    def arguments : Range(Int32, Int32)
      1..1
    end
  end
end
