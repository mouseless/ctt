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
    TYPE_ANY        = "any"
    TYPE_PRIMITIVES = [TYPE_STRING, TYPE_NUMBER, TYPE_INTEGER, TYPE_BOOLEAN]
    TYPE_ANY_OF     = [TYPE_STRING, TYPE_NUMBER, TYPE_BOOLEAN, TYPE_JSON]
    TYPE_VALUES     = TYPE_PRIMITIVES + [TYPE_JSON, TYPE_ANY]

    MARK_TYPE = TYPE_BOOLEAN
  end
end
