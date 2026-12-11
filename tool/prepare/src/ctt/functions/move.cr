module Ctt::Functions
  struct Move
    def self.check_named(
      syntax : Syntax::Declaration,
      named : Declarations::Value,
      attribute : Attributes::Attribute,
    ) : Nil
      id = Move.id_name(named.syntax)
      if attribute.attaches_values? && attribute.collection.list?
        return unless id

        shown = "'#{named.text}'"
        raise Attributes::TypeMismatchError.new(named.position, syntax.property, attribute.item_types, shown)
      end
      return if id

      names = attribute.collection.hash? ? [Schemas::Schema::TYPE_HASH] : attribute.item_types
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
      check_named(syntax, item, attribute, checking)
      check_position(position, checking) { |neighbour| check_named(syntax, neighbour, attribute, checking) }
    end

    private def check_items(call : Declarations::Value, attribute : Attributes::Attribute, checking : Checking) : Nil
    end

    def arguments : Range(Int32, Int32)
      2..2
    end
  end
end
