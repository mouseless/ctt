module Ctt::Functions
  struct Nth
    def check(call : Declarations::Value, checking : Checking) : Nil
      call.args.each { |argument| Functions.check(argument, checking) }
    end

    def given(call : Declarations::Value, checking : Checking) : Given?
      call.args.first.given(checking).try(&.item)
    end

    def arguments : Range(Int32, Int32)
      2..2
    end
  end
end
