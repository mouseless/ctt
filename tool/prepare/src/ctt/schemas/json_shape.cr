module Ctt::Schemas
  module JsonShape
    TYPES = [
      Schema::TYPE_HASH, Schema::TYPE_LIST, Schema::TYPE_STRING,
      Schema::TYPE_NUMBER, Schema::TYPE_BOOLEAN, Schema::TYPE_NULL,
    ]
    SHAPING_KEYS = [
      Schema::KEY_REF, Schema::KEY_PROPERTIES, Schema::KEY_ITEMS, Schema::KEY_ENUM,
      Schema::KEY_ANY_OF, Schema::KEY_ONE_OF, Schema::KEY_ANY_KEY, Schema::KEY_CONST,
    ]

    def self.json?(shape : JSON::Any) : Bool
      type = shape[Schema::KEY_TYPE]? || return untyped?(shape)
      types = types(type) || return false
      return false if shape[Schema::KEY_REF]? && !mark_def?(shape)
      return !shape[Schema::KEY_ITEMS]? && !mark_def?(shape) if types == [Schema::TYPE_LIST]

      (TYPES - types).empty?
    end

    def self.types(type : JSON::Any?) : Array(String)?
      type = type || return nil

      type.as_a?.try(&.compact_map(&.as_s?)) || type.as_s?.try { |single| [single] }
    end

    def self.mark_def?(json : JSON::Any) : Bool
      json[Schema::KEY_REF]?.try(&.as_s?) == Schema::MARK_DEF
    end

    private def self.untyped?(shape : JSON::Any) : Bool
      SHAPING_KEYS.none? { |key| shape[key]? }
    end
  end
end
