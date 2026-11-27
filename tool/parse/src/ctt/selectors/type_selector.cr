require "./simple_selector"

module Ctt::Selectors
  struct TypeSelector < SimpleSelector
    getter? pseudo : Bool

    def initialize(
      name : String, position : Position,
      @pseudo : Bool = false,
    )
      super(name, position)
    end

    def to_s(io : IO) : Nil
      io << ':' if pseudo?
      io << name
    end
  end
end
