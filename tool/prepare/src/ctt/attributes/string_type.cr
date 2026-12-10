require "./data_type"

module Ctt::Attributes
  struct StringType < DataType
    NAME = Schemas::Schema::TYPE_STRING

    def name : String
      NAME
    end

    def takes?(value : Trees::Value?) : Bool
      value.try(&.raw).is_a?(String)
    end

    def takes_type?(given : DataType, names : Bool) : Bool
      super || (names && given.is_a?(EnumType))
    end

    def text? : Bool
      true
    end

    def empty : Trees::Value?
      Trees::Value.new("")
    end
  end
end
