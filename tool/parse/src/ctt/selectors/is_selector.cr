require "./logical_selector"

module Ctt::Selectors
  struct IsSelector < LogicalSelector
    NAME        = "is"
    NAME_TARGET = "target-is"

    def initialize(
      position : Position, selectors : Array(Syntax::Selector),
      target : Bool = false,
    )
      super(target ? NAME_TARGET : NAME, position, selectors, target)
    end

    def paths? : Bool
      true
    end
  end
end
