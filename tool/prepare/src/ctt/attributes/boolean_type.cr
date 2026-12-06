require "./data_type"

module Ctt::Attributes
  struct BooleanType < DataType
    NAME = Schemas::Schema::TYPE_BOOLEAN

    def name : String
      NAME
    end

    def takes?(value : Trees::Value?) : Bool
      value.try(&.raw).is_a?(Bool)
    end

    def empty : Trees::Value?
      nil
    end
  end
end
