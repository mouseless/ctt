module Ctt::Attributes
  abstract struct DataType
    def self.of(value : Trees::Value?) : DataType?
      case raw = value.try(&.raw)
      when Bool   then BooleanType.new
      when Int    then IntegerType.new
      when Float  then raw == raw.trunc ? IntegerType.new : NumberType.new
      when String then StringType.new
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
      end
    end

    def self.first(names : Array(String)?) : DataType?
      names.try &.each { |name| named(name).try { |found| return found } }
    end

    def self.shown_refused(names : Array(String), value : Trees::Value?) : String?
      names.each { |name| named(name).try(&.shown_refused(value)).try { |shown| return shown } }
    end

    def self.shown(name : String) : String
      named(name).try(&.shown) || name.naming.article
    end

    def self.takes?(names : Array(String), value : Trees::Value?) : Bool
      names.any? { |name| named(name).try(&.takes?(value)) }
    end

    def takes?(value : JSON::Any | Trees::Value) : Bool
      takes?(value.is_a?(JSON::Any) ? value.to_value : value.as(Trees::Value?))
    end

    abstract def name : String
    abstract def takes?(value : Trees::Value?) : Bool
    abstract def empty : Trees::Value?

    def shown : String
      name.naming.article
    end

    def shown_plural : String
      name.wording.plural
    end

    def json? : Bool
      false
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
