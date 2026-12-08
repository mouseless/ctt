module Ctt::Schemas
  class Schema
    ROOT_NAME = "cttl"

    TYPE_INTEGER    = "integer"
    TYPE_NUMBER     = "number"
    TYPE_STRING     = "string"
    TYPE_BOOLEAN    = "boolean"
    TYPE_JSON       = "json"
    TYPE_ENUM       = "enum"
    TYPE_UNION      = "union"
    TYPE_PRIMITIVES = [TYPE_STRING, TYPE_NUMBER, TYPE_INTEGER, TYPE_BOOLEAN]
    TYPE_VALUES     = TYPE_PRIMITIVES + [TYPE_JSON]

    MARK_TYPE = TYPE_BOOLEAN
  end
end
