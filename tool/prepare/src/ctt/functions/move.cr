module Ctt::Functions
  struct Move
    def self.check_named(syntax : Syntax::Declaration, named : Declarations::Value, attribute : Attributes::Attribute) : Nil
      id = Move.id_name(named.syntax)
      if attribute.holds_values? && attribute.collection.list?
        return unless id

        raise Attributes::TypeMismatchError.new(named.position, syntax.property, attribute.item_names, "'#{named.text}'")
      end
      return if id

      names = attribute.collection.hash? ? [Schemas::Schema::TYPE_HASH] : attribute.item_names
      raise Attributes::TypeMismatchError.new(named.position, syntax.property, names, "a string")
    end

    def check(
      syntax : Syntax::Declaration,
      call : Declarations::Value,
      attribute : Attributes::Attribute,
      checking : Checking,
    ) : Nil
      super
      item, position = call.args
      [item, (position.args.first? if position.kind.call?)].compact.each do |named|
        next check_call(syntax, named, attribute, checking) if named.kind.call?
        values = attribute.holds_values? && attribute.collection.list?
        next Move.check_named(syntax, named, attribute) if Move.id_name(named.syntax) || !values

        named.check_quoted
        named.check_literal(syntax, attribute.item_names)
      end
    end

    private def check_call(
      syntax : Syntax::Declaration,
      named : Declarations::Value,
      attribute : Attributes::Attribute,
      checking : Checking,
    ) : Nil
      Functions.check(named, checking)
      return if checking.read_tree

      given = named.given(checking) || return

      Remove.check_given(syntax, named, given, attribute)
    end

    private def check_items(call : Declarations::Value, attribute : Attributes::Attribute, checking : Checking) : Nil
    end

    def arguments : Range(Int32, Int32)
      2..2
    end
  end
end
