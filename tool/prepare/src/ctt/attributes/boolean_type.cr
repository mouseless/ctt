module Ctt::Attributes
  struct BooleanType
    def name : String
      NAME
    end

    def takes?(value : JSON::Any) : Bool
      value.raw.is_a?(Bool)
    end

    def empty : JSON::Any?
      nil
    end
  end
end
