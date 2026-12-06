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
  end
end
