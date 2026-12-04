module Ctt::Functions
  struct Insert
    def check(call : Declarations::Value, checking : Checking) : Nil
      call.args.each_with_index do |argument, at|
        next Functions.check(argument, checking) unless at == POSITION
        next if argument.kind.name? && {FIRST, LAST}.includes?(argument.text)
        next argument.args.each { |neighbour| Functions.check(neighbour, checking) } if argument.kind.call?

        Functions.check(argument, checking)
      end
    end

    def given(call : Declarations::Value, checking : Checking) : Given?
      call.args.first.given(checking)
    end

    def arguments : Range(Int32, Int32)
      3..3
    end
  end
end
