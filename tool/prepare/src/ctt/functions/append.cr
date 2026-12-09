module Ctt::Functions
  struct Append
    def check(
      syntax : Syntax::Declaration,
      call : Declarations::Value,
      attribute : Attributes::Attribute,
      checking : Checking,
    ) : Nil
      single = attribute.collection.single? || attribute.collection.hash? && attribute.holds_values?
      raise AppendOnSingleError.new(call.position, syntax.property) if single

      names = attribute.item_types
      call.args.each do |argument|
        argument.check_literal(syntax, names)
        check_values(call, argument, checking)
      end
    end

    private def check_values(call : Declarations::Value, argument : Declarations::Value, checking : Checking) : Nil
      Functions.check(argument, checking) if argument.kind.call?
      node = argument.given(checking).try(&.node_or_warn(argument, "#{call.text}()", checking.selectors)) || return

      raise Attributes::CustomNodeError.new(argument.position, "#{call.text}()", node.naming.article)
    end

    def arguments : Range(Int32, Int32)
      1..MANY
    end
  end
end
