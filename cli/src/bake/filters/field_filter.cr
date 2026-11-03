require "./filter"

module Bake::Filters
  # `[name$=description]`, or a bare `[field]`, true when the field is truthy
  # as in JavaScript. On a member's fields, or on an annotation's.
  struct FieldFilter < Filter
    OPERATORS = {"=", "^=", "$=", "*="}
    # `[value>=100]`, numbers only; not built yet.
    RANGES = {"<", "<=", ">", ">="}

    getter operator : String?
    getter expected : Syntax::Value?

    def initialize(name : String, position : Position, @operator : String? = nil, @expected : Syntax::Value? = nil)
      super(name, position)
    end

    def matches?(member : Domain::Member) : Bool
      matches?(member.json)
    end

    def matches?(object : Hash(String, JSON::Any)) : Bool
      actual = Domain::Naming.field(object, name)
      expected = self.expected
      return truthy?(actual) unless expected

      text = actual.try(&.as_s?)
      case operator
      when "^=" then !!text.try(&.starts_with?(wanted(expected)))
      when "$=" then !!text.try(&.ends_with?(wanted(expected)))
      when "*=" then !!text.try(&.includes?(wanted(expected)))
      else           expected.literal? && !expected.kind.text? ? actual == expected.to_json_any : text == wanted(expected)
      end
    end

    def failure(member : Domain::Member) : Miss
      failure(member.json, nil)
    end

    # `on` names the annotation whose properties these are.
    def failure(object : Hash(String, JSON::Any), on : String?) : Miss
      miss = Miss.new.text("expected ").value(to_s)
      on.try { |owner| miss.text(" on ").value(owner) }
      actual = Domain::Naming.field(object, name)

      miss.text(" but #{name} is ").value(actual ? actual.to_json : "missing")
    end

    def to_s(io : IO) : Nil
      io << '[' << name
      expected.try { |value| io << operator << value }
      io << ']'
    end

    # Text as written; a kebab name as the model writes it.
    private def wanted(expected : Syntax::Value) : String
      expected.kind.name? ? Domain::Naming.pascal(expected.text) : expected.text
    end

    private def truthy?(value : JSON::Any?) : Bool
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
