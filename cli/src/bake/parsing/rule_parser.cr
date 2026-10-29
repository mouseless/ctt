module Bake::Parsing
  class RuleParser
    def initialize(@parsers : ParserRegistry)
    end

    def parse : Syntax::Rule
      first = cursor.current
      selectors = [@parsers.selectors.parse]
      while cursor.accept?(TokenKind::Comma)
        selectors << @parsers.selectors.parse
      end

      order, default = @parsers.orders.parse
      cursor.fail(first, "'!default' goes on declarations") if default

      open = cursor.expect(TokenKind::LeftBrace, "{")
      declarations = [] of Syntax::Declaration
      cursor.until_closed(open) { declarations << @parsers.declarations.parse }

      Syntax::Rule.new(selectors, declarations, first.position, first.comment, order)
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
