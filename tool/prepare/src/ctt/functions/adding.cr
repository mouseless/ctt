module Ctt::Functions
  abstract struct AddingFunction
    def check(
      syntax : Syntax::Declaration,
      call : Declarations::Value,
      attribute : Attributes::Attribute,
      checking : Checking,
    ) : Nil
      single = attribute.collection.single? || attribute.holds_value_hash?
      raise AddOnSingleError.new(call.position, call.text, syntax.property) if single

      check_place(syntax, call, attribute, checking)
      names = attribute.item_types
      call.args[added_from..].each do |argument|
        argument.check_literal(syntax, names)
        check_values(call, argument, checking)
      end
    end

    private def check_place(
      syntax : Syntax::Declaration,
      call : Declarations::Value,
      attribute : Attributes::Attribute,
      checking : Checking,
    ) : Nil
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
