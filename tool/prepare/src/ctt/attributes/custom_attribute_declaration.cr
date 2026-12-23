require "../declarations/declaration"

module Ctt::Attributes
  class CustomAttributeDeclaration < Declarations::Declaration
    def custom_attribute? : Bool
      true
    end
  end
end
