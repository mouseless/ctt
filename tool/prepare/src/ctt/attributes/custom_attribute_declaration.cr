require "../declarations/declaration"

module Ctt::Attributes
  struct CustomAttributeDeclaration < Declarations::Declaration
    def custom_attribute? : Bool
      true
    end
  end
end
