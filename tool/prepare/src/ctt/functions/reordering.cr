module Ctt::Functions
  abstract struct ReorderingFunction
    def check(
      syntax : Syntax::Declaration,
      call : Declarations::Value,
      attribute : Attributes::Attribute,
      checking : Checking,
    ) : Nil
      raise ReorderOnSingleError.new(call.position, call.text, syntax.property) if attribute.collection.single?

      check_items(call, attribute, checking)
    end

    private abstract def check_items(
      call : Declarations::Value,
      attribute : Attributes::Attribute,
      checking : Checking,
    ) : Nil
  end
end
