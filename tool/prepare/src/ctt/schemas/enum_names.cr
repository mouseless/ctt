module Ctt::Schemas
  class EnumNames
    KEYWORDS = [
      Syntax::Value::WORD_AUTO,
      Syntax::Value::WORD_NONE,
      Syntax::Value::WORD_EMPTY,
    ] + Syntax::Value::BOOLEANS.keys

    def initialize(@attribute : String, @errors : Array(Error))
    end

    def read(type : Syntax::EnumType) : Attributes::EnumType
      names = Set(String).new
      type.names.each do |name|
        Diagnostics::Collecting.collect(@errors) { names << listed(name, names) }
      end

      Attributes::EnumType.new(names.to_a)
    end

    private def listed(name : Syntax::NamedType, names : Set(String)) : String
      raise EnumNameTwiceError.new(name.position, @attribute, name.name) if names.includes?(name.name)
      raise EnumKeywordError.new(name.position, @attribute, name.name) if !name.exact && KEYWORDS.includes?(name.name)

      name.name
    end
  end
end
