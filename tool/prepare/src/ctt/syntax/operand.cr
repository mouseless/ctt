module Ctt::Syntax
  class Operand
    getter declared : Declarations::Value { Declarations::Value.of(value) }
  end
end
