require "./simple_selector"
require "./attribute_reader"
require "./attribute_matcher"

module Ctt::Selectors
  struct AttributeSelector < SimpleSelector
    include AttributeReader

    RANGES = {"<", "<=", ">", ">="}

    def self.truthy?(node : Trees::Node, name : String) : Bool
      truthy?(node.attribute_value(name), node.hash?(name))
    end

    def self.truthy?(
      value : JSON::Any?,
      hash : Bool = false,
    ) : Bool
      raw = value.try(&.raw)
      case raw
      when Nil, false then false
      when Int64      then raw != 0
      when Float64    then raw != 0
      when String     then !raw.empty?
      when Array      then !raw.empty?
      when Hash       then !(hash && raw.empty?)
      else                 true
      end
    end

    @expected_json : JSON::Any?

    getter matcher : AttributeMatcher
    getter expected : Syntax::Value?

    def initialize(
      name : String, position : Position,
      @matcher : AttributeMatcher = AttributeMatcher::Equal,
      @expected : Syntax::Value? = nil,
    )
      super(name, position)
      @expected_json = @expected.try(&.to_json_any)
    end

    def matches?(node : Trees::Node) : Bool
      actual = value(node)
      expected = self.expected
      expected_json = @expected_json
      return AttributeSelector.truthy?(actual, node.hash?(name)) || node.parent?(name) unless expected && expected_json

      text = actual.try(&.as_s?)
      case matcher
      in .includes?  then node.holds?(name, expected_json)
      in .prefix?    then !!text.try(&.starts_with?(expected.text))
      in .suffix?    then !!text.try(&.ends_with?(expected.text))
      in .substring? then !!text.try(&.includes?(expected.text))
      in .equal?     then expected.kind.text? ? text == expected.text : actual == expected_json
      end
    end

    def failure(node : Trees::Node) : Miss
      actual = value(node)

      Miss.new.text("expected ").value(to_s).text(" but #{name} is ").value(actual ? actual.to_json : "missing")
    end

    def tested(miss : Miss, held : String, node : Trees::Node) : Miss
      actual = value(node)
      return miss.text(" but its #{held}'s #{name} is ").value("missing") unless actual

      miss.text(" but its #{held} has ").value("#{name}=#{actual.to_json}")
    end

    private def value(node : Trees::Node) : JSON::Any?
      return JSON::Any.new(node.id.text) if node.node_type.id?(name)

      name.naming.value_in(node.json)
    end

    def to_s(io : IO) : Nil
      io << '[' << name
      expected.try { |value| io << matcher << value }
      io << ']'
    end
  end
end
