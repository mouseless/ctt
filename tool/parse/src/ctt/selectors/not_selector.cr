require "./logical_selector"

module Ctt::Selectors
  struct NotSelector < LogicalSelector
    NAME        = "not"
    NAME_SOURCE = "source-not"

    def initialize(position : Position, selectors : Array(Syntax::Selector), sourced : Bool = false)
      super(sourced ? NAME_SOURCE : NAME, position, selectors, sourced)
    end

    def paths? : Bool
      true
    end
  end
end
