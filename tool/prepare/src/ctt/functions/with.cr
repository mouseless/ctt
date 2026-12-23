module Ctt::Functions
  struct With
    include ListItems

    def check(call : Declarations::Value, checking : Checking) : Nil
      check_list(call, checking)
      checking = item_checking(call, checking)
      call.args.each_with_index do |argument, at|
        if at == POSITION
          next check_position(argument, checking) { |neighbour| Functions.check_item(neighbour, checking) }
        end

        Functions.check_item(argument, checking)
        argument.refuse_node(call, checking)
      end
    end

    def given(call : Declarations::Value, checking : Checking) : Given?
      call.args.first.given(checking).try(&.copy_with(or_node: nil))
    end

    def arguments : Range(Int32, Int32)
      3..3
    end
  end
end
