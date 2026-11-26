require "./registered_parser"

module Ctt::Parsing
  class AttributeSelectorParser
    include RegisteredParser

    def parse(
      open : Token,
      close : TokenKind = TokenKind::RightBracket,
    ) : Selectors::SimpleSelector
      attribute_key = @parsers.token.attribute_name(@parsers.token.name)
      if cursor.current.kind == close
        cursor.advance

        return Selectors::AttributeSelector.new(attribute_key.text, open.position)
      end

      if @parsers.subtype_selector.start?
        simple_selectors = @parsers.subtype_selector.parse_subtype_selectors
        cursor.expect(close)

        return Selectors::AttributeNodeSelector.new(attribute_key.text, open.position, simple_selectors)
      end

      matcher = read_attr_matcher(close)
      operand = parse_operand(matcher)
      cursor.expect(close)

      Selectors::AttributeSelector.new(attribute_key.text, open.position, matcher, operand)
    end

    private def read_attr_matcher(close : TokenKind) : Selectors::AttributeMatcher
      token = cursor.current
      if Selectors::AttributeSelector::RANGES.includes?(token.text)
        raise Diagnostics::NotSupportedError.new(token.position, token.text)
      end

      matcher = Selectors::AttributeMatcher.from_text?(token.text)
      unless matcher
        expected = "'=', '^=', '$=', '*=', '~=' or '#{Punctuation::TEXTS[close]}'"

        raise ExpectedError.new(token.position, expected, cursor.describe(token))
      end

      cursor.advance

      matcher
    end

    private def parse_operand(matcher : Selectors::AttributeMatcher) : Syntax::Value
      operand = @parsers.token.number_in_range(cursor.current)
      raise Diagnostics::NotSupportedError.new(operand.position, "(…)") if operand.kind.left_paren?

      kind = case operand.kind
             when .text?   then Syntax::ValueKind::Text
             when .number? then Syntax::ValueKind::Number
             when .name?   then literal_kind(operand)
             else
               raise ExpectedError.new(operand.position, "a value after '#{matcher.text}'", cursor.describe(operand))
             end

      cursor.advance

      Syntax::Value.new(kind, operand.text, operand.position)
    end

    private def literal_kind(operand : Token) : Syntax::ValueKind
      ValueParser::LITERALS[operand.text]? || raise Declarations::UnquotedTextError.new(operand.position, operand.text)
    end
  end
end
