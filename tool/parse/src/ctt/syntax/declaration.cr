module Ctt::Syntax
  record Declaration,
    property : String,
    values : Array(Value),
    position : Position,
    order : OrderSpec?,
    place : ContentPlace? = nil do
    CONTENT = "content"

    def value : Value
      values.first
    end
  end
end
