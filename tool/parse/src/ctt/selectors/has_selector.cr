require "./logical_selector"

module Ctt::Selectors
  struct HasSelector < LogicalSelector
    NAME        = "has"
    NAME_SOURCE = "source-has"

    def initialize(position : Position, selectors : Array(Syntax::Selector), sourced : Bool = false)
      super(sourced ? NAME_SOURCE : NAME, position, selectors, sourced)
    end

    def paths? : Bool
      false
    end
  end
end
