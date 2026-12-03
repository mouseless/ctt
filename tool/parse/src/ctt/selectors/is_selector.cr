require "./logical_selector"

module Ctt::Selectors
  struct IsSelector < LogicalSelector
    NAME = "is"

    def initialize(position : Position, selectors : Array(Syntax::Selector))
      super(NAME, position, selectors)
    end

    def paths? : Bool
      true
    end
  end
end
