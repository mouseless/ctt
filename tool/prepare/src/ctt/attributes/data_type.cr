module Ctt::Attributes
  alias Taken = Array(DataType) | Array(String)

  abstract struct DataType
    def self.of(value : Trees::Value?) : DataType?
      case raw = value.try(&.raw)
      when Bool        then BooleanType.new
      when Int         then IntegerType.new
      when Float       then raw == raw.trunc ? IntegerType.new : NumberType.new
      when String      then StringType.new
      when Trees::Json then JsonType.new
      end
    end

    def self.literal(kind : Syntax::ValueKind) : DataType?
      case kind
      when .text?    then StringType.new
      when .number?  then NumberType.new
      when .boolean? then BooleanType.new
      when .json?    then JsonType.new
      end
    end

    def self.named(name : String) : DataType?
      case name
      when Schemas::Schema::TYPE_STRING  then StringType.new
      when Schemas::Schema::TYPE_NUMBER  then NumberType.new
      when Schemas::Schema::TYPE_INTEGER then IntegerType.new
      when Schemas::Schema::TYPE_BOOLEAN then BooleanType.new
      when Schemas::Schema::TYPE_JSON    then JsonType.new
      when Schemas::Schema::TYPE_ANY     then UnionType.any
      end
    end

    def self.first(names : Array(String)?) : DataType?
      names.try &.each { |name| named(name).try { |found| return found } }
    end

    def self.shown_refused(types : Array(DataType), value : Trees::Value?) : String?
      types.each { |type| type.shown_refused(value).try { |shown| return shown } }
    end

    def self.shown(name : String) : String
      named(name).try(&.shown) || name.naming.article
    end

    def self.takes?(types : Array(DataType), value : Trees::Value?) : Bool
      types.any?(&.takes?(value))
    end

    def self.flat(types : Array(DataType)) : Array(DataType)
      types.flat_map { |type| type.as?(UnionType).try { |union| flat(union.value_types) } || [type] }
    end

    def self.names_only?(flat : Array(DataType)) : Bool
      flat.any?(EnumType) && flat.none?(StringType)
    end

    def self.enum_of(types : Array(DataType)) : EnumType?
      flat(types).each { |type| return type if type.is_a?(EnumType) }
    end

    def self.data(types : Taken) : Array(DataType)
      types.as?(Array(DataType)) || [] of DataType
    end

    def takes_written?(value : Trees::Value) : Bool
      takes?(value) || takes?(Trees::Value.json(value))
    end

    def takes_type?(given : DataType, names : Bool) : Bool
      self == given || (given.numeric? && numeric?)
    end

    abstract def name : String
    abstract def takes?(value : Trees::Value?) : Bool
    abstract def empty : Trees::Value?

    def ==(other : DataType) : Bool
      other.class == self.class
    end

    def shown : String
      name.naming.article
    end

    def shown_taken : String
      shown
    end

    def shown_listed : String
      shown_taken
    end

    def shown_plural : String
      name.wording.plural
    end

    def json? : Bool
      false
    end

    def takes_json? : Bool
      json?
    end

    def names_only? : Bool
      DataType.names_only?(DataType.flat([self]))
    end

    def numeric? : Bool
      false
    end

    def text? : Bool
      false
    end

    def shown_refused(value : Trees::Value?) : String?
      nil
    end
  end
end
