module Ctt::Schemas
  class Schema
    ROOT_NAME  = "cttl"
    ROOT_SHOWN = ":root"

    TYPE_NULL       = "null"
    TYPE_INTEGER    = Attributes::IntegerType::NAME
    TYPE_NUMBER     = Attributes::NumberType::NAME
    TYPE_STRING     = Attributes::StringType::NAME
    TYPE_BOOLEAN    = Attributes::BooleanType::NAME
    TYPE_ID         = TYPE_STRING
    TYPE_LIST       = "array"
    TYPE_HASH       = "object"
    TYPE_PRIMITIVES = [TYPE_STRING, TYPE_NUMBER, TYPE_INTEGER, TYPE_BOOLEAN]

    MARK_DEF  = "#/$defs/$Mark"
    MARK_TYPE = TYPE_BOOLEAN
  end
end
