module Ctt::Selectors
  struct AttributeSelector
    ID = "id"

    def self.truthy?(node : Trees::Node, name : String) : Bool
      attribute = node.node_type.attribute_named(name)
      return true if attribute && attribute.holds_nodes? && !node.children_of(attribute.key).empty?
      return false if attribute && attribute.attribute_type.node_type?

      truthy?(node.attribute_value(name), node.empty_hash_falsy?(name))
    end

    def self.truthy?(
      value : Trees::Value?,
      empty_hash_falsy : Bool = false,
    ) : Bool
      case raw = value.try(&.raw)
      when Trees::Json             then truthy?(raw.value.to_value, true)
      when Nil, Trees::None, false then false
      when Int64                   then raw != 0
      when Float64                 then raw != 0
      when String                  then !raw.empty?
      when Array                   then !raw.empty?
      when Hash                    then !(empty_hash_falsy && raw.empty?)
      else                              true
      end
    end

    @context : Functions::Applying? = nil
    @settled : Box(AttributeSelector)? = nil

    protected setter context : Functions::Applying?
    protected setter settled : Box(AttributeSelector)?

    def bound(context : Functions::Context) : SimpleSelector
      return self unless computed?

      copy = dup
      copy.context = Functions::Applying.new(context)
      copy.settled = settled(context)

      copy
    end

    def at(node : Trees::Node) : SimpleSelector
      return self unless computed? && name.naming.same?(ID)

      judged(node) || self
    end

    def matches?(node : Trees::Node) : Bool
      reaching(node).try { |targets| return reached?(node, targets) } if computed?
      return judged(node).try(&.matches?(node)) || false if computed?
      expected.try { |operand| return lacking?(node, operand.kind.empty?) if operand.kind.none? || operand.kind.empty? }

      actual = value(node)
      expected = self.expected
      expected_value = @expected_value
      return held?(node, actual) || node.parent?(name) unless expected && expected_value

      text = actual.try(&.as_s?)
      return named?(node, text) if expected.kind.name?
      text_matches?(text, expected).try { |matched| return matched }

      case matcher
      in .prefix?, .suffix?, .substring? then false
      in .includes?                      then node.holds?(name, expected_value)
      in .equal?                         then actual == expected_value
      in .less?                          then compared(actual, expected_value) { |given, wanted| given < wanted }
      in .less_or_equal?                 then compared(actual, expected_value) { |given, wanted| given <= wanted }
      in .greater?                       then compared(actual, expected_value) { |given, wanted| given > wanted }
      in .greater_or_equal?              then compared(actual, expected_value) { |given, wanted| given >= wanted }
      end
    end

    def pinned : String?
      return nil unless matcher.equal?

      operand = expected || return nil
      return operand.kind.text? ? operand.text : nil unless computed?

      @settled.try { |settled| return settled.object.pinned }
      return nil unless operand.kind.call? && operand.text == Functions::Scope::NAME

      applying = @context || return nil
      Declarations::Value.of(operand).evaluate(applying.testing(applying.context.node)).value.try(&.raw.as?(String))
    end

    def key?(key : String) : Bool
      return false if computed? || !name.naming.same?(ID)

      expected = self.expected || return true
      text_matches?(key, expected) || false
    end

    def failure(node : Trees::Node) : Miss
      reaching(node).try { |targets| return unreached(node, targets) } if computed?
      judged(node).try { |literal| return literal.failure(node) } if computed?
      actual = value(node)

      shown = actual ? written(node, actual) : "missing"
      shown = Transforming::History.json_written(actual) if actual && actual.json?

      Miss.new.text("expected ").value(to_s).text(" but #{name} is ").value(shown)
    end

    def tested(miss : Miss, held : String, node : Trees::Node) : Miss
      actual = value(node)
      return miss.text(" but its #{held}'s #{name} is ").value("missing") unless actual

      miss.text(" but its #{held} has ").value("#{name}=#{written(node, actual)}")
    end

    private def written(node : Trees::Node, actual : Trees::Value) : String
      Transforming::History.named(node, name, actual) || actual.to_json
    end

    private def named?(node : Trees::Node, text : String?) : Bool
      operand = expected || return false
      listing = node.node_type.attribute_named(name).try(&.enum_type) || return false
      listed = listing.matching(operand.text, operand.exact)
      return listed.any? { |each_name| node.holds?(name, Trees::Value.new(each_name)) } if matcher.includes?

      listed.includes?(text)
    end

    private def lacking?(node : Trees::Node, empty : Bool) : Bool
      attribute = node.node_type.attribute_named(name)
      return lacking_children?(node, attribute.key, empty) if attribute && attribute.attribute_type.node_type?

      actual = value(node)
      if matcher.includes?
        items = actual.try(&.as_a?) || return false

        return items.any? { |item| empty ? empty?(item) : item.none? }
      end
      return false unless matcher.equal?
      return actual.try(&.as_json?).try(&.as_h?).try(&.empty?) || false if empty && actual.try(&.json?)

      empty ? empty?(actual) : actual.nil? || actual.none?
    end

    private def held?(node : Trees::Node, actual : Trees::Value?) : Bool
      held = node.node_type.attribute_named(name).try(&.holds_nodes?)

      held ? AttributeSelector.truthy?(node, name) : AttributeSelector.truthy?(actual, node.empty_hash_falsy?(name))
    end

    private def lacking_children?(node : Trees::Node, attribute_key : String, empty : Bool) : Bool
      return false unless matcher.equal?

      held = node.values[attribute_key]?
      empty ? held.as?(Trees::Items).try(&.empty?) || false : held.nil?
    end

    private def empty?(value : Trees::Value?) : Bool
      case raw = value.try(&.raw)
      when Trees::Json         then raw.value.as_h?.try(&.empty?) || false
      when String, Array, Hash then raw.empty?
      when Int64, Float64      then raw == 0
      else                          false
      end
    end

    private def reaching(node : Trees::Node) : Array(Trees::Node)?
      attribute = node.node_type.attribute_named(name) || return nil
      return nil unless attribute.attribute_type.ref?
      @settled.try { |settled| return settled.object.expected.try(&.kind.none?) ? nil : [] of Trees::Node }

      applying = @context || return nil
      operand = expected || return nil

      result = Declarations::Value.of(operand).evaluate(applying.testing(node))
      result.nodes unless result.none?
    end

    private def unreached(node : Trees::Node, targets : Array(Trees::Node)) : Miss
      miss = Miss.new.text("expected ").value(to_s)
      held = node.referenced(name)
      return miss.text(" but it has no #{name}") if held.empty?

      miss.text(" but #{name} is ").value(shown(held))
      targets.empty? ? miss : miss.text(", not ").value(shown(targets))
    end

    private def shown(nodes : Array(Trees::Node)) : String
      nodes.join(", ", &.shown_ref_id)
    end

    private def reached?(node : Trees::Node, targets : Array(Trees::Node)) : Bool
      held = node.referenced(name)
      return targets.any? { |target| held.includes?(target) } if matcher.includes?

      held.size == 1 && targets.size == 1 && held.first.same?(targets.first)
    end

    private def settled(context : Functions::Context) : Box(AttributeSelector)?
      return nil unless context.holder

      operand = expected || return nil
      return nil unless operand.kind.call? && operand.text == Functions::Var::NAME

      Box.new(literal_of(Declarations::Value.of(operand).evaluate(context).value))
    end

    private def judged(node : Trees::Node) : AttributeSelector?
      @settled.try { |settled| return settled.object }

      applying = @context || return nil
      operand = expected || return nil
      listing = node.node_type.attribute_named(name).try(&.enum_type)
      testing = applying.testing(node).copy_with(listing: listing, listed: name)
      literal_of(Declarations::Value.of(operand).evaluate(testing).value)
    end

    def settled_on(item : Trees::Value) : SimpleSelector?
      return self unless computed?
      return nil unless item?(expected)

      copy = dup
      copy.settled = Box.new(literal_of(item))

      copy
    end

    private def literal_of(value : Trees::Value?) : AttributeSelector
      AttributeSelector.new(name, position, matcher, literal(value, expected.try(&.position) || position))
    end

    private def literal(given : Trees::Value?, at : Position) : Syntax::Value
      case raw = given.try(&.raw)
      when String     then Syntax::Value.new(Syntax::ValueKind::Text, raw, at)
      when Int, Float then Syntax::Value.new(Syntax::ValueKind::Number, raw.to_s, at)
      when Bool       then Syntax::Value.new(Syntax::ValueKind::Boolean, raw.to_s, at)
      when Trees::Json, Array, Hash
        Syntax::Value.new(Syntax::ValueKind::Json, given.to_json, at)
      else Syntax::Value.new(Syntax::ValueKind::None, Syntax::Value::WORD_NONE, at)
      end
    end

    private def text_matches?(text : String?, expected : Syntax::Value) : Bool?
      case matcher
      in .prefix?    then !!text.try(&.starts_with?(expected.text))
      in .suffix?    then !!text.try(&.ends_with?(expected.text))
      in .substring? then !!text.try(&.includes?(expected.text))
      in .equal?     then text == expected.text if expected.kind.text?
      in .includes?, .less?, .less_or_equal?, .greater?, .greater_or_equal?
        nil
      end
    end

    private def compared(actual : Trees::Value?, expected : Trees::Value, & : Float64, Float64 -> Bool) : Bool
      given = number(actual) || return false
      wanted = number(expected) || return false

      yield given, wanted
    end

    private def number(value : Trees::Value?) : Float64?
      case raw = value.try(&.raw)
      when Int, Float then raw.to_f
      end
    end

    private def value(node : Trees::Node) : Trees::Value?
      return Trees::Value.new(node.id.text) if node.node_type.id?(name)

      node.value_named(name)
    end
  end
end
