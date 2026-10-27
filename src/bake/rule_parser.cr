module Bake
  class RuleParser
    def initialize(@parsers : ParserRegistry)
    end

    def parse : Rule
      first = cursor.current
      selectors = [@parsers.selectors.parse]
      while cursor.accept?(TokenKind::Comma)
        selectors << @parsers.selectors.parse
      end
      open = cursor.expect(TokenKind::LeftBrace, "{")
      declarations = [] of Declaration
      cursor.until_closed(open) { declarations << @parsers.declarations.parse }

      Rule.new(selectors, declarations, first.position, first.comment)
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
