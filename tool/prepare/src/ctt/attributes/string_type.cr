require "./data_type"

module Ctt::Attributes
  struct StringType < DataType
    def name : String
      Schemas::Schema::TYPE_STRING
    end

    def takes?(value : JSON::Any) : Bool
      value.raw.is_a?(String)
    end

    def empty : JSON::Any?
      JSON::Any.new("")
    end
  end
end
