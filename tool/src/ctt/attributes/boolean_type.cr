require "./data_type"

module Ctt::Attributes
  struct BooleanType < DataType
    def name : String
      Schemas::Schema::TYPE_BOOLEAN
    end

    def takes?(value : JSON::Any) : Bool
      value.raw.is_a?(Bool)
    end

    def empty : JSON::Any?
      nil
    end
  end
end
