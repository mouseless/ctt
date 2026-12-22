require "./simple_selector"

module Ctt::Selectors
  struct ScopeSelector < SimpleSelector
    NAME = "scope"

    def initialize(position : Position)
      super(NAME, position)
    end

    def computed? : Bool
      true
    end

    def to_s(io : IO) : Nil
      raise "BUG: :scope turns into a root before it's written"
    end
  end
end
