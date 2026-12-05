require "./simple_selector"

module Ctt::Selectors
  struct ComputedIdSelector < SimpleSelector
    TEXT = "#(...)"

    @value : Box(Syntax::Value)

    def initialize(position : Position, value : Syntax::Value)
      super(TEXT, position)
      @value = Box.new(value)
    end

    def value : Syntax::Value
      @value.object
    end

    def computed? : Bool
      true
    end

    def to_s(io : IO) : Nil
      io << "#(" << value << ')'
    end
  end
end
