require "./data_type"

module Ctt::Attributes
  struct IntegerType < DataType
    def name : String
      Schemas::Schema::TYPE_INTEGER
    end

    def takes?(value : JSON::Any) : Bool
      raw = value.raw
      raw.is_a?(Int) || (raw.is_a?(Float) && raw == raw.trunc)
    end

    def numeric? : Bool
      true
    end

    def shown_refused(value : JSON::Any) : String?
      value.to_json if value.raw.is_a?(Float)
    end

    def empty : JSON::Any?
      JSON::Any.new(0_i64)
    end
  end
end
