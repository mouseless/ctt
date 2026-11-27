require "../declarations/step"

module Ctt::Config
  struct CustomAttributeStep < Declarations::Step
    def custom_attribute? : Bool
      true
    end
  end
end
