require "./data_type"

module Ctt::Attributes
  struct StringType < DataType
    NAME = Schemas::Schema::TYPE_STRING

    def name : String
      NAME
    end

    def takes?(value : JSON::Any) : Bool
      value.raw.is_a?(String)
    end

    def text? : Bool
      true
    end

    def empty : JSON::Any?
      JSON::Any.new("")
    end
  end
end
