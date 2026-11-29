module Ctt::Functions
  struct Remove
    def self.finds?(call : Declarations::Value) : Bool
      call.args.any? { |argument| argument.kind.call? && argument.text == Select::NAME }
    end

    def check(
      declaration : Syntax::Declaration,
      call : Declarations::Value,
      attribute : Attributes::Attribute,
      checking : Checking,
    ) : Nil
      raise RemoveOnSingleError.new(call.position, declaration.property) if attribute.collection.single? || attribute.collection.hash? && attribute.holds_values?

      names = attribute.item_names
      call.args.each do |argument|
        argument.check_quoted
        next argument.check_literal(declaration, names) unless argument.kind.call?

        Functions.check(argument, checking)
        given = argument.given(checking) || next

        check_items(declaration, argument, given, attribute)
      end
    end

    private def check_items(
      declaration : Syntax::Declaration,
      call : Declarations::Value,
      given : Functions::Given,
      attribute : Attributes::Attribute,
    ) : Nil
      shown = if attribute.holds_values?
                given.shown_misfit_values(attribute.data_types)
              else
                given.shown_misfit_nodes(attribute.item_names.first)
              end
      return unless shown

      raise Attributes::TypeMismatchError.new(call.position, declaration.property, attribute.item_names, shown)
    end

    def arguments : Range(Int32, Int32)
      1..MANY
    end
  end
end
