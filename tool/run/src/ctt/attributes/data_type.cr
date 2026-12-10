module Ctt::Attributes
  abstract struct DataType
    def self.shown(value : Trees::Value) : String
      case value.raw
      when String         then Schemas::Schema::TYPE_STRING.naming.article
      when Int64, Float64 then Schemas::Schema::TYPE_NUMBER.naming.article
      when Bool           then Schemas::Schema::TYPE_BOOLEAN.naming.article
      when Trees::Json    then JsonType::SHOWN
      else                     Functions::Given::VALUE
      end
    end
  end
end
