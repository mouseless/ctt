module Ctt::Functions
  struct With
    include ListItems

    def check(call : Declarations::Value, checking : Checking) : Nil
      checking = item_checking(call, checking)
      call.args.each_with_index do |argument, at|
        next check_values(call, argument, checking) unless at == POSITION

        check_position(argument, checking) { |neighbour| Functions.check_item(neighbour, checking) }
      end
    end

    private def check_values(call : Declarations::Value, argument : Declarations::Value, checking : Checking) : Nil
      Functions.check_item(argument, checking)
      node = argument.given(checking).try(&.node_or_warn(argument, "#{call.text}()", checking.selectors)) || return

      raise Attributes::CustomNodeError.new(argument.position, "#{call.text}()", node.naming.article)
    end

    def given(call : Declarations::Value, checking : Checking) : Given?
      call.args.first.given(checking).try(&.copy_with(or_node: nil))
    end

    def arguments : Range(Int32, Int32)
      3..3
    end
  end
end
