require "./logical_selector"

module Ctt::Selectors
  class IsSelector < LogicalSelector
    NAME        = "is"
    NAME_SOURCE = "source-is"

    def initialize(position : Position, selectors : Array(Syntax::Selector), sourced : Bool = false)
      super(sourced ? NAME_SOURCE : NAME, position, selectors, sourced)
    end

    def paths? : Bool
      true
    end
  end
end
