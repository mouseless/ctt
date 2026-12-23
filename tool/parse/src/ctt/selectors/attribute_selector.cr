require "./simple_selector"
require "./attribute_reader"
require "./attribute_matcher"

module Ctt::Selectors
  class AttributeSelector < SimpleSelector
    include AttributeReader

    @expected_value : Trees::Value?

    getter matcher : AttributeMatcher
    getter operand : Syntax::Operand?
    getter? computed : Bool

    def initialize(
      name : String, position : Position,
      @matcher : AttributeMatcher = AttributeMatcher::Equal,
      expected : Syntax::Value? = nil,
      @computed : Bool = false,
    )
      super(name, position)
      @operand = expected.try { |value| Syntax::Operand.new(value) }
      @expected_value = expected.try(&.to_value)
    end

    def expected : Syntax::Value?
      operand.try(&.value)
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
