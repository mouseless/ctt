module Bake::Parsing
  # `<select>`, `select(child.marked, child.other)`: a selector list, not
  # values.
  class SelectParser
    def initialize(@parsers : ParserRegistry)
    end

    # From after its name.
    def parse(name : Token) : Syntax::Value
      cursor.advance
      selectors = @parsers.selector_list.parse
      cursor.expect(TokenKind::RightParen, ")")

      Syntax::Value.new(Syntax::ValueKind::Call, name.text, name.position, selectors: selectors)
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
