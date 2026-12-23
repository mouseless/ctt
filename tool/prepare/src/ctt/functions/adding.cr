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
        Functions.check(argument, checking) if argument.kind.call?
        argument.refuse_node(call, checking)
      end
    end

    private def check_place(
      syntax : Syntax::Declaration,
      call : Declarations::Value,
      attribute : Attributes::Attribute,
      checking : Checking,
    ) : Nil
    end

    def arguments : Range(Int32, Int32)
      1..MANY
    end
  end
end
