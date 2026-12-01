require "./data_type"

module Ctt::Attributes
  struct NumberType < DataType
    NAME = Schemas::Schema::TYPE_NUMBER

    def name : String
      NAME
    end

    def takes?(value : JSON::Any) : Bool
      raw = value.raw
      raw.is_a?(Int) || raw.is_a?(Float)
    end

    def numeric? : Bool
      true
    end

    def empty : JSON::Any?
      JSON::Any.new(0_i64)
    end
  end
end
