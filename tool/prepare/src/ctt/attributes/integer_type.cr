require "./data_type"

module Ctt::Attributes
  struct IntegerType < DataType
    NAME = Schemas::Schema::TYPE_INTEGER

    def name : String
      NAME
    end

    def takes?(value : Trees::Value?) : Bool
      raw = value.try(&.raw)
      raw.is_a?(Int) || (raw.is_a?(Float) && raw == raw.trunc)
    end

    def numeric? : Bool
      true
    end

    def shown_refused(value : Trees::Value?) : String?
      value.to_json if value.try(&.raw).is_a?(Float)
    end

    def empty : Trees::Value?
      Trees::Value.new(0_i64)
    end
  end
end
