require "./simple_selector"
require "./attribute_reader"
require "./attribute_matcher"

module Ctt::Selectors
  struct AttributeSelector < SimpleSelector
    include AttributeReader

    @expected_json : JSON::Any?

    getter matcher : AttributeMatcher
    getter expected : Syntax::Value?
    getter? computed : Bool

    def initialize(
      name : String, position : Position,
      @matcher : AttributeMatcher = AttributeMatcher::Equal,
      @expected : Syntax::Value? = nil,
      @computed : Bool = false,
    )
      super(name, position)
      @expected_json = @expected.try(&.to_json_any)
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
