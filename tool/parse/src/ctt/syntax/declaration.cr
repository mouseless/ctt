module Ctt::Syntax
  record Declaration,
    property : String,
    values : Array(Value),
    position : Position,
    order : OrderSpec?,
    place : ContentPlace? = nil,
    default : Position? = nil,
    exact : Bool = false do
    def value : Value
      values.first
    end

    def drops_picked? : Bool
      value.kind.none? && place.try(&.picks?) == true
    end
  end
end
