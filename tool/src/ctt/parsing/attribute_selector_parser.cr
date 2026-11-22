require "./registered_parser"

module Ctt::Parsing
  # `<attribute-selector>`: `[field]`, `[field matcher operand]`, or
  # `[field selectors]` on the node a field leads to, its selectors as a
  # compound's: `[a.b#x]` is `[a#x.b]`, so a matcher follows the field
  # alone. Inside `:attr(...)` the same, closed by `)`.
  class AttributeSelectorParser
    include RegisteredParser

    # From after its opening `[`, or `:attr(`, up to `close`.
    def parse(open : Token, close : TokenKind = TokenKind::RightBracket) : Selectors::SimpleSelector
      field = @parsers.token.name
      if cursor.current.kind == close
        cursor.advance

        return Selectors::AttributeSelector.new(field.text, open.position)
      end

      if @parsers.subtype_selector.start?
        simple_selectors = @parsers.subtype_selector.parse_subtype_selectors
        cursor.expect(close)

        return Selectors::AttributeNodeSelector.new(field.text, open.position, simple_selectors)
      end

      matcher = read_attr_matcher(close)
      operand = parse_operand(matcher)
      cursor.expect(close)

      Selectors::AttributeSelector.new(field.text, open.position, matcher, operand)
    end

    # `<attr-matcher>`
    private def read_attr_matcher(close : TokenKind) : Selectors::AttributeMatcher
      token = cursor.current
      if Selectors::AttributeSelector::RANGES.includes?(token.text)
        raise Diagnostics::NotSupportedError.new(token.position, token.text)
      end

      matcher = Selectors::AttributeMatcher.from_text?(token.text)
      unless matcher
        expected = "'=', '^=', '$=', '*=', '~=' or '#{Symbols::TEXTS[close]}'"

        raise ExpectedError.new(token.position, expected, cursor.describe(token))
      end

      cursor.advance

      matcher
    end

    # `<operand>`; a computed one, `(...)`, isn't built yet.
    private def parse_operand(matcher : Selectors::AttributeMatcher) : Syntax::Value
      operand = cursor.current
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
      ValueParser::LITERALS[operand.text]? || raise Transforming::UnquotedTextError.new(operand.position, operand.text)
    end
  end
end
