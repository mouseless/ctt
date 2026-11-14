module Ctt::Parsing
  # `<attribute-selector>`: `[field]`, `[field matcher operand]`, or
  # `[field selectors]` on the node a field leads to, its selectors as a
  # compound's: `[a.b#x]` is `[a#x.b]`, so a matcher follows the field
  # alone. Inside `:attr(...)` the same, closed by `)`.
  class AttributeSelectorParser
    def initialize(@parsers : ParserRegistry)
    end

    # From after its opening `[`, or `:attr(`, up to `close`.
    def parse(open : Token, close : TokenKind = TokenKind::RightBracket) : Selectors::SimpleSelector
      field = cursor.expect_name
      if cursor.current.kind == close
        cursor.advance
        return Selectors::AttributeSelector.new(field.text, open.position)
      end

      if @parsers.subtype_selector.start?
        simple_selectors = @parsers.subtype_selector.parse_subtype_selectors
        cursor.expect(close, closing(close))

        return Selectors::AttributeNodeSelector.new(field.text, open.position, simple_selectors)
      end

      matcher = read_attr_matcher(close)
      operand = parse_operand(matcher)
      cursor.expect(close, closing(close))

      Selectors::AttributeSelector.new(field.text, open.position, matcher.text, operand)
    end

    # `<attr-matcher>`: `=`, `^=`, `$=`, `*=` or `~=`; `<` and the like
    # aren't built yet.
    private def read_attr_matcher(close : TokenKind) : Token
      matcher = cursor.current
      if Selectors::AttributeSelector::RANGES.includes?(matcher.text)
        raise Diagnostics::NotSupportedError.new(matcher.position, matcher.text)
      end

      unless Selectors::AttributeSelector::MATCHERS.includes?(matcher.text)
        expected = "'=', '^=', '$=', '*=', '~=' or '#{closing(close)}'"
        raise ExpectedError.new(matcher.position, expected, cursor.describe(matcher))
      end

      cursor.advance
    end

    # `<operand>`: quoted text, a number, `true` or `false`; a computed one,
    # `(...)`, isn't built yet.
    private def parse_operand(matcher : Token) : Syntax::Value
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

    # `true`, `false` or `none`; any other name is text left unquoted.
    private def literal_kind(operand : Token) : Syntax::ValueKind
      ValueParser::LITERALS[operand.text]? || raise Transforming::UnquotedTextError.new(operand.position, operand.text)
    end

    private def closing(close : TokenKind) : String
      close.right_bracket? ? "]" : ")"
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
