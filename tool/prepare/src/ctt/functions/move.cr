module Ctt::Functions
  struct Move
    def check(
      syntax : Syntax::Declaration,
      call : Declarations::Value,
      attribute : Attributes::Attribute,
      checking : Checking,
    ) : Nil
      super
      item, position = call.args
      [item, (position.args.first? if position.kind.call?)].compact.each do |named|
        Move.check_named(syntax, named, attribute)
      end
    end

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

    private def check_items(call : Declarations::Value, attribute : Attributes::Attribute, checking : Checking) : Nil
    end

    def arguments : Range(Int32, Int32)
      2..2
    end
  end
end
