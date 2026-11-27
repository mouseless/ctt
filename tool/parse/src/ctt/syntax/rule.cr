module Ctt::Syntax
  record Rule,
    selectors : Array(Selector),
    declarations : Array(Declaration),
    position : Position,
    reason : String?,
    orders : Array(OrderSpec),
    block : Bool = false,
    parents : Array(Selector) = [] of Selector,
    optional : Bool = false,
    only_nested : Bool = false do
    def text : String
      selectors.map(&.text).join(", ")
    end
  end
end
