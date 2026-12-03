require "./logical_selector"

module Ctt::Selectors
  struct HasSelector < LogicalSelector
    NAME = "has"

    def initialize(position : Position, selectors : Array(Syntax::Selector))
      super(NAME, position, selectors)
    end

    def paths? : Bool
      false
    end
  end
end
