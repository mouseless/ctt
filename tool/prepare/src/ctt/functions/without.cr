module Ctt::Functions
  struct Without
    include ListItems

    def check(call : Declarations::Value, checking : Checking) : Nil
      checking = item_checking(call, checking)
      call.args.each { |argument| Functions.check_item(argument, checking) }
    end

    def given(call : Declarations::Value, checking : Checking) : Given?
      call.args.first.given(checking)
    end

    def arguments : Range(Int32, Int32)
      2..MANY
    end
  end
end
