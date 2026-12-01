module Ctt::Schemas
  class Schema
    ROOT_NAME = "cttl"

    TYPE_INTEGER    = "integer"
    TYPE_NUMBER     = "number"
    TYPE_STRING     = "string"
    TYPE_BOOLEAN    = "boolean"
    TYPE_PRIMITIVES = [TYPE_STRING, TYPE_NUMBER, TYPE_INTEGER, TYPE_BOOLEAN]

    MARK_TYPE = TYPE_BOOLEAN
  end
end
