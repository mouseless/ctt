module Ctt::Functions
  struct Nth
    include ListItems

    def given(call : Declarations::Value, checking : Checking) : Given?
      call.args.first.given(checking).try(&.item)
    end

    def arguments : Range(Int32, Int32)
      2..2
    end
  end
end
