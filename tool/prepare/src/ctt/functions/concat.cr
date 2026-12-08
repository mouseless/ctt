module Ctt::Functions
  struct Concat
    def check(call : Declarations::Value, checking : Checking) : Nil
      Functions.check_texts(call, call.args, checking)
    end

    def given(call : Declarations::Value, checking : Checking) : Given?
      list = call.args.any? { |argument| argument.given(checking).try(&.shape.list?) }

      Given.text(list ? GivenShape::List : GivenShape::Value)
    end

    def arguments : Range(Int32, Int32)
      1..MANY
    end
  end
end
