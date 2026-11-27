require "../declarations/step"

module Ctt::Attributes
  struct CustomAttributeStep < Declarations::Step
    def custom_attribute? : Bool
      true
    end
  end
end
