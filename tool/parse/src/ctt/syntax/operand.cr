require "./value"

module Ctt::Syntax
  class Operand
    getter value : Value

    def initialize(@value : Value)
    end
  end
end
