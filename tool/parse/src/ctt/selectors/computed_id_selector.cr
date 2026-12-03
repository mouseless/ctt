require "./simple_selector"

module Ctt::Selectors
  struct ComputedIdSelector < SimpleSelector
    TEXT = "#(...)"

    getter value : Syntax::Value

    def initialize(position : Position, @value : Syntax::Value)
      super(TEXT, position)
    end

    def computed? : Bool
      true
    end

    def to_s(io : IO) : Nil
      io << "#(" << value << ')'
    end
  end
end
