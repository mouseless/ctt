module Ctt::Selectors
  struct MatcherCheck
    ITSELF = "it"

    def initialize(
      @attribute : Attributes::Attribute, @data_type : Attributes::DataType,
      @matcher : AttributeMatcher, @expected : Syntax::Value,
      @given : Functions::Given? = nil,
    )
    end

    def held : String
      name = @data_type.name
      several = "a #{@attribute.collection.hash? ? "hash" : "list"} of"
      single = @attribute.collection.single?
      return single ? "#{name.naming.article} mark" : "#{several} #{name} marks" if @attribute.attribute_type.mark?

      single ? name.naming.article : "#{several} #{name.wording.plural}"
    end

    def always? : Bool
      @matcher.on_text? && @expected.kind.empty?
    end

    def mismatch : String?
      return lacking_value if lacking? && @matcher.equal?

      collection = @attribute.collection
      return ITSELF unless @matcher.on_items? ? collection.list? : collection.single?
      return ITSELF if @matcher.on_text? && !@data_type.text?
      return ITSELF if @matcher.on_numbers? && !@data_type.numeric?
      return lacking_item if lacking?
      return nil if @matcher.on_text?

      @given.try { |given| return computed_mismatch(given) }
      return (literal unless @expected.kind.number?) if @matcher.on_numbers?

      operand = @expected.to_json_any
      return nil if @data_type.takes?(operand)

      @data_type.shown_refused(operand) || literal
    end

    private def lacking? : Bool
      @expected.kind.null? || @expected.kind.empty?
    end

    private def lacking_value : String?
      return nil if @expected.kind.null? || !@attribute.collection.single?

      @expected.text unless @data_type.empty
    end

    private def lacking_item : String?
      return @expected.text unless @matcher.on_items?
      return (@expected.text unless @data_type.empty) if @expected.kind.empty?

      @expected.text unless @data_type.takes?(JSON::Any.new(nil))
    end

    private def computed_mismatch(given : Functions::Given) : String?
      return given.shown_values unless given.shape.value?

      types = given.values || return nil
      return nil if types.any? { |type| type.numeric? ? @data_type.numeric? : type.name == @data_type.name }

      given.shown_item
    end

    private def literal : String?
      Attributes::DataType.literal(@expected.kind).try(&.name.naming.article)
    end
  end
end
