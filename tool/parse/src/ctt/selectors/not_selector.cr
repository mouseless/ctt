require "./logical_selector"

module Ctt::Selectors
  struct NotSelector < LogicalSelector
    NAME = "not"

    def initialize(position : Position, selectors : Array(Syntax::Selector))
      super(NAME, position, selectors)
    end

    def paths? : Bool
      true
    end
  end
end
