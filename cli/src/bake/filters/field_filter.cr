require "./filter"

module Bake::Filters
  # `[name$="Description"]`, or a bare `[field]`, true when the field is
  # truthy as in JavaScript. Text is matched as written.
  struct FieldFilter < Filter
    OPERATORS = {"=", "^=", "$=", "*="}
    # `[value>=100]`, numbers only; not built yet.
    RANGES = {"<", "<=", ">", ">="}

    getter operator : String?
    getter expected : Syntax::Value?

    def initialize(name : String, position : Position, @operator : String? = nil, @expected : Syntax::Value? = nil)
      super(name, position)
    end

    def matches?(node : Domain::Node) : Bool
      actual = Domain::Naming.field(node.json, name)
      expected = self.expected
      return FieldFilter.truthy?(actual) unless expected

      text = actual.try(&.as_s?)
      case operator
      when "^=" then !!text.try(&.starts_with?(expected.text))
      when "$=" then !!text.try(&.ends_with?(expected.text))
      when "*=" then !!text.try(&.includes?(expected.text))
      else           expected.kind.text? ? text == expected.text : actual == expected.to_json_any
      end
    end

    def failure(node : Domain::Node) : Miss
      actual = Domain::Naming.field(node.json, name)

      Miss.new.text("expected ").value(to_s).text(" but #{name} is ").value(actual ? actual.to_json : "missing")
    end

    def to_s(io : IO) : Nil
      io << '[' << name
      expected.try { |value| io << operator << value }
      io << ']'
    end

    def self.truthy?(value : JSON::Any?) : Bool
      raw = value.try(&.raw)
      case raw
      when Nil, false then false
      when Int64      then raw != 0
      when Float64    then raw != 0
      when String     then !raw.empty?
      else                 true
      end
    end
  end
end
