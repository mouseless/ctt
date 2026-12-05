module Ctt::Selectors
  struct AttributeSelector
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

    @context : Box(Functions::Context)? = nil

    protected setter context : Box(Functions::Context)?

    def bound(context : Functions::Context) : SimpleSelector
      return self unless computed?

      copy = dup
      copy.context = Box.new(context)

      copy
    end

    def matches?(node : Trees::Node) : Bool
      return judged(node).try(&.matches?(node)) || false if computed?
      expected.try { |operand| return lacking?(node, operand.kind.empty?) if operand.kind.null? || operand.kind.empty? }

      actual = value(node)
      expected = self.expected
      expected_json = @expected_json
      return AttributeSelector.truthy?(actual, node.hash?(name)) || node.parent?(name) unless expected && expected_json

      text = actual.try(&.as_s?)
      case matcher
      in .includes?         then node.holds?(name, expected_json)
      in .prefix?           then !!text.try(&.starts_with?(expected.text))
      in .suffix?           then !!text.try(&.ends_with?(expected.text))
      in .substring?        then !!text.try(&.includes?(expected.text))
      in .equal?            then expected.kind.text? ? text == expected.text : actual == expected_json
      in .less?             then compared(actual, expected_json) { |given, wanted| given < wanted }
      in .less_or_equal?    then compared(actual, expected_json) { |given, wanted| given <= wanted }
      in .greater?          then compared(actual, expected_json) { |given, wanted| given > wanted }
      in .greater_or_equal? then compared(actual, expected_json) { |given, wanted| given >= wanted }
      end
    end

    def failure(node : Trees::Node) : Miss
      judged(node).try { |literal| return literal.failure(node) } if computed?
      actual = value(node)

      Miss.new.text("expected ").value(to_s).text(" but #{name} is ").value(actual ? actual.to_json : "missing")
    end

    def tested(miss : Miss, held : String, node : Trees::Node) : Miss
      actual = value(node)
      return miss.text(" but its #{held}'s #{name} is ").value("missing") unless actual

      miss.text(" but its #{held} has ").value("#{name}=#{actual.to_json}")
    end

    private def lacking?(node : Trees::Node, empty : Bool) : Bool
      actual = value(node)
      if matcher.includes?
        items = actual.try(&.as_a?) || return false

        return items.any? { |item| empty ? empty?(item) : item.raw.nil? }
      end
      return false unless matcher.equal?

      empty ? empty?(actual) : actual.try(&.raw).nil?
    end

    private def empty?(value : JSON::Any?) : Bool
      case raw = value.try(&.raw)
      when String, Array, Hash then raw.empty?
      when Int64, Float64      then raw == 0
      else                          false
      end
    end

    private def judged(node : Trees::Node) : AttributeSelector?
      context = @context.try(&.object) || return nil
      operand = expected || return nil
      given = Declarations::Value.of(operand).evaluate(context.testing(node)).value

      AttributeSelector.new(name, position, matcher, literal(given, operand.position))
    end

    private def literal(given : JSON::Any?, at : Position) : Syntax::Value
      case raw = given.try(&.raw)
      when String     then Syntax::Value.new(Syntax::ValueKind::Text, raw, at)
      when Int, Float then Syntax::Value.new(Syntax::ValueKind::Number, raw.to_s, at)
      when Bool       then Syntax::Value.new(Syntax::ValueKind::Boolean, raw.to_s, at)
      else                 Syntax::Value.new(Syntax::ValueKind::Null, Syntax::Value::WORD_NULL, at)
      end
    end

    private def compared(actual : JSON::Any?, expected : JSON::Any, & : Float64, Float64 -> Bool) : Bool
      given = number(actual) || return false
      wanted = number(expected) || return false

      yield given, wanted
    end

    private def number(value : JSON::Any?) : Float64?
      case raw = value.try(&.raw)
      when Int, Float then raw.to_f
      end
    end

    private def value(node : Trees::Node) : JSON::Any?
      return JSON::Any.new(node.id.text) if node.node_type.id?(name)

      name.naming.value_in(node.json)
    end
  end
end
