module Ctt::Functions
  struct Remove
    def self.finds?(call : Declarations::Value) : Bool
      call.args.any? { |argument| argument.kind.call? && argument.text == Select::NAME || Move.id_name(argument.syntax) }
    end

    def self.check_given(
      syntax : Syntax::Declaration,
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

      raise Attributes::TypeMismatchError.new(call.position, syntax.property, attribute.item_names, shown)
    end

    def check(
      syntax : Syntax::Declaration,
      call : Declarations::Value,
      attribute : Attributes::Attribute,
      checking : Checking,
    ) : Nil
      raise RemoveOnSingleError.new(call.position, syntax.property) if attribute.collection.single?

      names = attribute.item_names
      call.args.each do |argument|
        next Move.check_named(syntax, argument, attribute) if Move.id_name(argument.syntax) || attribute.collection.hash? && !argument.kind.call?
        raise RemoveOnSingleError.new(call.position, syntax.property) if attribute.collection.hash? && attribute.holds_values?

        argument.check_quoted
        next argument.check_literal(syntax, names) unless argument.kind.call?

        Functions.check(argument, checking)
        given = argument.given(checking) || next

        Remove.check_given(syntax, argument, given, attribute)
      end
    end

    def arguments : Range(Int32, Int32)
      1..MANY
    end
  end
end
