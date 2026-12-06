module Ctt::Functions
  struct Keys
    def check(call : Declarations::Value, checking : Checking) : Nil
      call.args.each do |argument|
        Functions.check(argument, checking)
        given = argument.given(checking) || next
        next if given.reaches_nodes? || given.values && (given.shape.hash? || given.shape.entry?)

        raise KeysOfError.new(argument.position, given.shown)
      end
    end

    def given(call : Declarations::Value, checking : Checking) : Given?
      Given.text(GivenShape::List)
    end

    def arguments : Range(Int32, Int32)
      1..1
    end
  end
end
