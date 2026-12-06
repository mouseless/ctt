require "./simple_selector"
require "./attribute_reader"
require "./attribute_matcher"

module Ctt::Selectors
  struct AttributeSelector < SimpleSelector
    include AttributeReader

    @expected_value : Trees::Value?

    getter matcher : AttributeMatcher
    @expected : Box(Syntax::Value)?
    getter? computed : Bool

    def initialize(
      name : String, position : Position,
      @matcher : AttributeMatcher = AttributeMatcher::Equal,
      expected : Syntax::Value? = nil,
      @computed : Bool = false,
    )
      super(name, position)
      @expected = expected.try { |value| Box.new(value) }
      @expected_value = expected.try(&.to_value)
    end

    def expected : Syntax::Value?
      @expected.try(&.object)
    end

    def to_s(io : IO) : Nil
      io << '[' << name
      expected.try do |value|
        io << matcher
        io << value
      end
      io << ']'
    end
  end
end
