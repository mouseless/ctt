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

      shown = listed? ? @data_type.shown_listed : @data_type.shown
      single ? shown : "#{several} #{@data_type.shown_plural}"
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
      return literal if @data_type.json? != @expected.kind.json?
      return named_mismatch if @expected.kind.name?
      return quoted_name if quoted_name?

      operand = @expected.to_value
      return nil if @data_type.takes?(operand)

      @data_type.shown_refused(operand) || literal
    end

    private def listing : Attributes::EnumType?
      Attributes::DataType.enum_of([@data_type])
    end

    private def listed? : Bool
      return false unless @expected.kind.name?

      listing.try(&.matching(@expected.text, @expected.exact).empty?) || false
    end

    private def named_mismatch : String?
      names = listing.try(&.names) || return nil

      "#{@expected.text}#{@expected.text.naming.hint(names)}" if listed?
    end

    private def quoted_name? : Bool
      @expected.kind.text? && !@data_type.text? && !listing.nil?
    end

    private def quoted_name : String
      written = listing.try(&.written(@expected.text))

      "#{Attributes::StringType.new.shown}#{written.try { |name| "; write #{name}" }}"
    end

    private def lacking? : Bool
      @expected.kind.none? || @expected.kind.empty?
    end

    private def lacking_value : String?
      return nil if @expected.kind.none? || !@attribute.collection.single?

      @expected.text unless @data_type.empty
    end

    private def lacking_item : String?
      return @expected.text unless @matcher.on_items?
      return (@expected.text unless @data_type.empty) if @expected.kind.empty?

      @expected.text unless @data_type.takes?(Trees::NONE)
    end

    private def computed_mismatch(given : Functions::Given) : String?
      return given.shown_values unless given.shape.value?

      types = given.values || return nil
      return nil if types.any? { |type| Functions::Given.takes?([@data_type], type) }

      given.shown_item
    end

    private def literal : String?
      Attributes::DataType.literal(@expected.kind).try(&.shown)
    end
  end
end
