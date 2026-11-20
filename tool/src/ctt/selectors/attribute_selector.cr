require "./simple_selector"
require "./attribute_reader"

module Ctt::Selectors
  # `[name$="Description"]`, or a bare `[field]`, true when the field is
  # truthy as in JavaScript. Text is matched as written; `[tags~="sale"]`
  # matches a list holding the value.
  struct AttributeSelector < SimpleSelector
    include AttributeReader

    MATCHERS = {"=", "^=", "$=", "*=", "~="}
    # `[value>=100]`, numbers only; not built yet.
    RANGES = {"<", "<=", ">", ">="}

    getter matcher : String?
    getter expected : Syntax::Value?

    def initialize(name : String, position : Position, @matcher : String? = nil, @expected : Syntax::Value? = nil)
      super(name, position)
    end

    def matches?(node : Domain::Node) : Bool
      actual = value(node)
      expected = self.expected
      return AttributeSelector.truthy?(actual, node.hash?(name)) || node.parent?(name) unless expected

      return node.holds?(name, expected.to_json_any) if matcher == "~="

      text = actual.try(&.as_s?)
      case matcher
      when "^=" then !!text.try(&.starts_with?(expected.text))
      when "$=" then !!text.try(&.ends_with?(expected.text))
      when "*=" then !!text.try(&.includes?(expected.text))
      else           expected.kind.text? ? text == expected.text : actual == expected.to_json_any
      end
    end

    def failure(node : Domain::Node) : Miss
      actual = value(node)

      Miss.new.text("expected ").value(to_s).text(" but #{name} is ").value(actual ? actual.to_json : "missing")
    end

    # What it tested on the node an owner's attribute `held` reaches:
    # `but its child has path="other"`, or `but its child's path is missing`.
    def tested(miss : Miss, held : String, node : Domain::Node) : Miss
      actual = value(node)
      return miss.text(" but its #{held}'s #{name} is ").value("missing") unless actual

      miss.text(" but its #{held} has ").value("#{name}=#{actual.to_json}")
    end

    # The ID is the node's, given or generated.
    private def value(node : Domain::Node) : JSON::Any?
      return JSON::Any.new(node.id.text) if node.node_type.id?(name)

      Domain::Naming.field(node.json, name)
    end

    def to_s(io : IO) : Nil
      io << '[' << name
      expected.try { |value| io << matcher << value }
      io << ']'
    end

    def self.truthy?(node : Domain::Node, name : String) : Bool
      truthy?(node.field(name), node.hash?(name))
    end

    # An empty list is falsy, and an empty hash, while an empty child node,
    # `{}` too, is there.
    def self.truthy?(value : JSON::Any?, hash : Bool = false) : Bool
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
  end
end
