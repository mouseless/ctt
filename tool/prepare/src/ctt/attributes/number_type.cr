require "./data_type"

module Ctt::Attributes
  struct NumberType < DataType
    NAME = Schemas::Schema::TYPE_NUMBER

    def name : String
      NAME
    end

    def takes?(value : Trees::Value?) : Bool
      raw = value.try(&.raw)
      raw.is_a?(Int) || raw.is_a?(Float)
    end

    def numeric? : Bool
      true
    end

    def empty : Trees::Value?
      Trees::Value.new(0_i64)
    end
  end
end
