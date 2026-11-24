module Ctt::Syntax
  record ContentPlace, attribute : String, entries : Bool = false, key : Selectors::IdSelector? = nil,
    loose : Bool = false

  record Declaration, property : String, values : Array(Value), position : Position, order : OrderSpec?,
    place : ContentPlace? = nil do
    def value : Value
      values.first
    end
  end
end
