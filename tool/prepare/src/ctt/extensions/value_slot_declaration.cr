require "../declarations/attribute_declaration"

module Ctt::Extensions
  struct ValueSlotDeclaration < Declarations::AttributeDeclaration
    def read_values : Array(Syntax::Value)
      [] of Syntax::Value
    end

    def edited_names : Array(Int32)
      [] of Int32
    end
  end
end
