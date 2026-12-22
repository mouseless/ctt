module Ctt::Functions
  struct Remove
    def self.finds?(call : Declarations::Value) : Bool
      call.args.any? do |argument|
        argument.kind.call? && argument.text == Select::NAME || Move.id_name(argument.syntax)
      end
    end

    def self.check_given(
      syntax : Syntax::Declaration,
      call : Declarations::Value,
      given : Functions::Given,
      attribute : Attributes::Attribute,
    ) : Nil
      if attribute.holds_value_hash? && attribute.node_types.empty?
        shown = given.shown_misfit(attribute.collection, attribute.data_types) || return
        raise Attributes::TypeMismatchError.new(call.position, syntax.property, [Schemas::Schema::TYPE_HASH], shown)
      end
      shown = given.shown_misfit_item(attribute.held_keywords, attribute.data_types) || return

      raise Attributes::TypeMismatchError.new(call.position, syntax.property, attribute.item_types, shown)
    end

    def check(
      syntax : Syntax::Declaration,
      call : Declarations::Value,
      attribute : Attributes::Attribute,
      checking : Checking,
    ) : Nil
      raise RemoveOnSingleError.new(call.position, syntax.property) if attribute.collection.single?

      names = attribute.item_types
      call.args.each do |argument|
        named = Move.id_name(argument.syntax) || attribute.collection.hash? && !argument.kind.call?
        next Move.check_named(syntax, argument, attribute) if named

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
