module Ctt::Functions
  struct Insert
    private def check_place(
      syntax : Syntax::Declaration,
      call : Declarations::Value,
      attribute : Attributes::Attribute,
      checking : Checking,
    ) : Nil
      check_position(call.args[POSITION], checking) { |neighbour| check_named(syntax, neighbour, attribute, checking) }
    end

    def arguments : Range(Int32, Int32)
      2..MANY
    end
  end
end
