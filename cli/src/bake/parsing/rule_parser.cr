module Bake::Parsing
  class RuleParser
    def initialize(@parsers : ParserRegistry)
    end

    # The rule; nested rules aren't built yet. A list of one, as a rule
    # will hold the rules nested in it.
    def parse : Array(Syntax::Rule)
      first = cursor.current
      selectors = [@parsers.selector.parse]
      while cursor.accept?(TokenKind::Comma)
        selectors << @parsers.selector.parse
      end

      order, default = @parsers.order.parse
      @parsers.keeping { raise DefaultPlacementError.new(first.position) if default }

      [Syntax::Rule.new(selectors, parse_body, first.position, first.comment, order)]
    end

    # A rule's `{ ... }`: its declarations.
    private def parse_body : Array(Syntax::Declaration)
      open = cursor.expect(TokenKind::LeftBrace, "{")
      declarations = [] of Syntax::Declaration
      cursor.until_closed(open) do
        @parsers.recovering { declarations << @parsers.declaration.parse unless cursor.accept?(TokenKind::Semicolon) }
      end

      declarations
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
