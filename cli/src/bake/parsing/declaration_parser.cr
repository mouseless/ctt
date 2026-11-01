module Bake::Parsing
  # `property: value;`, with an order, and after `add: x` a block of
  # declarations editing what it added.
  class DeclarationParser
    LITERALS = {"true" => Syntax::ValueKind::Boolean, "false" => Syntax::ValueKind::Boolean, "null" => Syntax::ValueKind::Null}

    def initialize(@parsers : ParserRegistry)
    end

    def parse : Syntax::Declaration
      property = cursor.expect_name
      path = [property.text]
      while cursor.accept?(TokenKind::Dot)
        path << cursor.expect_name.text
      end

      cursor.expect_assignment
      value = parse_value
      order, default = @parsers.orders.parse
      raise Diagnostics::NotSupportedError.new(property.position, "!default") if default

      block = [] of Syntax::Declaration
      if cursor.current.kind.left_brace?
        open = cursor.advance
        cursor.until_closed(open) { @parsers.recovering { block << parse } }
      else
        cursor.end_statement
      end

      Syntax::Declaration.new(path.join('.'), value, property.position, order, block)
    end

    private def parse_value : Syntax::Value
      token = cursor.current
      kind = case token.kind
             when .text?   then Syntax::ValueKind::Text
             when .number? then Syntax::ValueKind::Number
             when .name?   then LITERALS[token.text]? || Syntax::ValueKind::Name
             else               raise ExpectedError.new(token.position, "a value", cursor.describe(token))
             end
      cursor.advance

      Syntax::Value.new(kind, token.text, token.position)
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
