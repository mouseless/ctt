module Ctt::Attributes
  abstract struct DataType
    def self.of(value : JSON::Any) : DataType?
      case raw = value.raw
      when Bool   then BooleanType.new
      when Int    then IntegerType.new
      when Float  then raw == raw.trunc ? IntegerType.new : NumberType.new
      when String then StringType.new
      end
    end

    def self.shown(value : JSON::Any) : String
      case value.raw
      when String         then Schemas::Schema::TYPE_STRING.naming.article
      when Int64, Float64 then Schemas::Schema::TYPE_NUMBER.naming.article
      when Bool           then Schemas::Schema::TYPE_BOOLEAN.naming.article
      else                     Functions::Given::VALUE
      end
    end

    def self.literal(kind : Syntax::ValueKind) : DataType?
      case kind
      when .text?    then StringType.new
      when .number?  then NumberType.new
      when .boolean? then BooleanType.new
      end
    end

    def self.named(name : String) : DataType?
      case name
      when Schemas::Schema::TYPE_STRING  then StringType.new
      when Schemas::Schema::TYPE_NUMBER  then NumberType.new
      when Schemas::Schema::TYPE_INTEGER then IntegerType.new
      when Schemas::Schema::TYPE_BOOLEAN then BooleanType.new
      end
    end

    def self.first(names : Array(String)?) : DataType?
      names.try &.each { |name| named(name).try { |found| return found } }
    end

    def self.shown_refused(names : Array(String), value : JSON::Any) : String?
      names.each { |name| named(name).try(&.shown_refused(value)).try { |shown| return shown } }
    end

    def self.takes?(names : Array(String), value : JSON::Any) : Bool
      names.any? { |name| named(name).try(&.takes?(value)) }
    end

    abstract def name : String
    abstract def takes?(value : JSON::Any) : Bool
    abstract def empty : JSON::Any?

    def numeric? : Bool
      false
    end

    def shown_refused(value : JSON::Any) : String?
      nil
    end
  end
end
