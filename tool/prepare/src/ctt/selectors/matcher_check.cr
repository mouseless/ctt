module Ctt::Selectors
  struct MatcherCheck
    ITSELF = "it"

    def initialize(
      @attribute : Attributes::Attribute, @data_type : Attributes::DataType,
      @matcher : AttributeMatcher, @expected : Syntax::Value,
    )
    end

    def held : String
      name = @data_type.name
      several = "a #{@attribute.collection.hash? ? "hash" : "list"} of"
      single = @attribute.collection.single?
      return single ? "#{name.naming.article} mark" : "#{several} #{name} marks" if @attribute.attribute_type.mark?

      single ? name.naming.article : "#{several} #{name}s"
    end

    def mismatch : String?
      collection = @attribute.collection
      return ITSELF unless @matcher.on_items? ? collection.list? : collection.single?
      return (ITSELF unless @data_type.text?) if @matcher.on_text?

      operand = @expected.to_json_any
      return nil if @data_type.takes?(operand)

      @data_type.shown_refused(operand) || Attributes::DataType.literal(@expected.kind).try(&.name.naming.article)
    end
  end
end
