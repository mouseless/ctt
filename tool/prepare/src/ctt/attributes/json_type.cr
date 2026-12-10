require "./data_type"

module Ctt::Attributes
  struct JsonType < DataType
    NAME  = Schemas::Schema::TYPE_JSON
    SHOWN = Syntax::Value::JSON_SHOWN

    def name : String
      NAME
    end

    def shown : String
      SHOWN
    end

    def shown_plural : String
      "#{SHOWN} values"
    end

    def json? : Bool
      true
    end

    def takes?(value : Trees::Value?) : Bool
      value.try(&.json?) || false
    end

    def empty : Trees::Value?
      Trees::Value.json(Trees::Value.new({} of String => Trees::Value))
    end
  end
end
