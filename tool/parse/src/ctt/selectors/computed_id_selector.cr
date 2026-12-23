require "./simple_selector"

module Ctt::Selectors
  class ComputedIdSelector < SimpleSelector
    TEXT = "#(...)"

    getter operand : Syntax::Operand

    def initialize(position : Position, value : Syntax::Value)
      super(TEXT, position)
      @operand = Syntax::Operand.new(value)
    end

    def value : Syntax::Value
      operand.value
    end

    def computed? : Bool
      true
    end

    def to_s(io : IO) : Nil
      io << "#(" << value << ')'
    end
  end
end
