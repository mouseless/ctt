module Ctt::Syntax
  record Rule,
    selectors : Array(Selector),
    declarations : Array(Declaration),
    position : Position,
    reason : String?,
    orders : Array(OrderSpec),
    block : Bool = false,
    parents : Array(Selector) = [] of Selector,
    allowed : Set(String) = Set(String).new,
    only_nested : Bool = false,
    error : DeclaredError? = nil,
    boxed_place : Box(ContentPlace)? = nil,
    markers : Array(Marker) = [] of Marker do
    OPTIONAL_CODES = ["no-hit", "nothing-built", "unknown-attribute"]
    ALLOWED_CODES  = [
      "empty-block", "extension-selector", "missing-item", "mixed-type", "no-hit", "nothing-built",
      "nothing-to-cross", "reads-later", "selector-on-value", "self-comparing-operand", "type-mismatch",
      "unknown-attribute",
    ]

    def place : ContentPlace?
      boxed_place.try(&.object)
    end

    def text : String
      selectors.map(&.text).join(", ")
    end

    def allows?(code : String) : Bool
      allowed.includes?(code)
    end
  end
end
