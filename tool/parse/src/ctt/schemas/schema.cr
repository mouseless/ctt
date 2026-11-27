module Ctt::Schemas
  class Schema
    ROOT_NAME  = "cttl"
    ROOT_SHOWN = ":root"

    TYPE_NULL       = "null"
    TYPE_INTEGER    = "integer"
    TYPE_NUMBER     = "number"
    TYPE_STRING     = "string"
    TYPE_BOOLEAN    = "boolean"
    TYPE_ID         = "string"
    TYPE_LIST       = "array"
    TYPE_HASH       = "object"
    TYPE_PRIMITIVES = [TYPE_STRING, TYPE_NUMBER, TYPE_INTEGER, TYPE_BOOLEAN]

    MARK_DEF  = "#/$defs/$Mark"
    MARK_TYPE = TYPE_BOOLEAN
  end
end
