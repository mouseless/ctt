require "./logical_selector"

module Ctt::Selectors
  struct NotSelector < LogicalSelector
    NAME        = "not"
    NAME_TARGET = "target-not"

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
