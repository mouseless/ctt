module Ctt::Functions
  module Positioning
    def check_position(position : Declarations::Value, checking : Checking, & : Declarations::Value ->) : Nil
      return if position.kind.name? && WORDS.includes?(position.text)
      return position.args.each { |neighbour| yield neighbour } if position.kind.call?

      Functions.check(position, checking)
    end

    private def check_named(
      syntax : Syntax::Declaration,
      named : Declarations::Value,
      attribute : Attributes::Attribute,
      checking : Checking,
    ) : Nil
      return check_named_call(syntax, named, attribute, checking) if named.kind.call?
      return Move.check_named(syntax, named, attribute) if Move.id_name(named.syntax) || !attribute.holds_value_list?

      named.check_literal(syntax, attribute.item_types)
    end

    private def check_named_call(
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
  end
end
