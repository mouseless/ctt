module Ctt::Imports
  module JsonSchema
    MARK_DEF       = "#/$defs/$Mark"
    NODE_DEF       = "#/$defs/$Node"
    ANY_DEF        = "#/$defs/$Any"
    KEY_DEFS       = "$defs"
    KEY_REF        = "$ref"
    KEY_PROPERTIES = "properties"
    KEY_ITEMS      = "items"
    KEY_DEFAULT    = "default"
    KEY_REQUIRED   = "required"
    KEY_TYPE       = "type"
    KEY_ENUM       = "enum"
    KEY_ANY_OF     = "anyOf"
    KEY_CONST      = "const"
    KEY_ONE_OF     = "oneOf"
    KEY_ANY_KEY    = "additionalProperties"
    REF_LOCAL      = "#/$defs/"
    REF_DEF        = "#/$defs/$Ref"
    REF_NODE_TYPE  = "$type"
    REL_DEF        = "#/$defs/$Rel"
    REL_ROLE       = "$role"
    REL_OPPOSITE   = "$opposite"
    ANY_TYPE       = ANY_DEF.lchop(REF_LOCAL)

    TYPES = [
      Schemas::Schema::TYPE_HASH, Schemas::Schema::TYPE_LIST, Schemas::Schema::TYPE_STRING,
      Schemas::Schema::TYPE_NUMBER, Schemas::Schema::TYPE_BOOLEAN, Schemas::Schema::TYPE_NULL,
    ]
    BUILT_IN_DEFS  = [MARK_DEF, REF_DEF, REL_DEF, NODE_DEF, ANY_DEF]
    BUILT_IN_TYPES = BUILT_IN_DEFS.map(&.lchop(REF_LOCAL))
    SHAPING_KEYS   = [
      KEY_REF, KEY_PROPERTIES, KEY_ITEMS, KEY_ENUM,
      KEY_ANY_OF, KEY_ONE_OF, KEY_ANY_KEY, KEY_CONST,
    ]

    def self.unknown_def(shape : JSON::Any) : String?
      ref = shape[KEY_REF]?.try(&.as_s?) || return nil
      return nil if ref.in?(BUILT_IN_DEFS)

      name = ref.lchop(REF_LOCAL)
      name if ref.starts_with?(REF_LOCAL) && name.starts_with?('$')
    end

    def self.json?(shape : JSON::Any) : Bool
      type = shape[KEY_TYPE]? || return untyped?(shape)
      types = types(type) || return false
      return false if shape[KEY_REF]? && !mark_def?(shape)
      return !shape[KEY_ITEMS]? && !mark_def?(shape) if types == [Schemas::Schema::TYPE_LIST]

      (TYPES - types).empty?
    end

    def self.types(type : JSON::Any?) : Array(String)?
      type = type || return nil

      type.as_a?.try(&.compact_map(&.as_s?)) || type.as_s?.try { |single| [single] }
    end

    def self.mark_def?(json : JSON::Any) : Bool
      json[KEY_REF]?.try(&.as_s?) == MARK_DEF
    end

    def self.literal_type(literal : JSON::Any) : String
      case literal.raw
      when Bool       then Schemas::Schema::TYPE_BOOLEAN
      when Int, Float then Schemas::Schema::TYPE_NUMBER
      else                 Schemas::Schema::TYPE_STRING
      end
    end

    def self.defs(
      json : JSON::Any,
      outer : String? = nil,
    ) : Hash(String, JSON::Any)
      found = {} of String => JSON::Any
      json[KEY_DEFS]?.try(&.as_h?).try &.each do |name, nested|
        next unless nested.as_h?

        full = outer ? "#{outer}#{Schemas::Schema::NAME_NESTED}#{name}" : name
        found[full] = nested
        found.merge!(defs(nested, full))
      end

      found
    end

    private def self.untyped?(shape : JSON::Any) : Bool
      SHAPING_KEYS.none? { |key| shape[key]? }
    end
  end
end
