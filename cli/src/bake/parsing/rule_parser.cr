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
      @parsers.keeping { raise DefaultPlacementError.new(first.position) if default }

      open = cursor.expect(TokenKind::LeftBrace, "{")
      declarations = [] of Syntax::Declaration
      cursor.until_closed(open) { @parsers.recovering { declarations << @parsers.declarations.parse unless cursor.accept?(TokenKind::Semicolon) } }

      Syntax::Rule.new(selectors, declarations, first.position, first.comment, order)
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
