module Ctt::Functions
  struct Append
    def check(
      declaration : Syntax::Declaration,
      call : Declarations::Value,
      attribute : Attributes::Attribute,
      checking : Checking,
    ) : Nil
      raise AppendOnSingleError.new(call.position, declaration.property) if attribute.collection.single? || attribute.collection.hash? && attribute.holds_values?

      names = attribute.item_names
      call.args.each do |argument|
        argument.check_quoted

        argument.check_literal(declaration, names)
      end
    end

    def arguments : Range(Int32, Int32)
      1..MANY
    end
  end
end
