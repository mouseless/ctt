require "./token_nonterminals"

module Ctt::Parsing
  # `@require "./base";`
  class RequireParser
    include TokenNonterminals

    def initialize(@parsers : ParserRegistry)
    end

    def parse : Syntax::Require
      cursor.advance
      path = read_path
      @parsers.keeping { cursor.expect(TokenKind::Semicolon, ";") }

      Syntax::Require.new(path.text, path.position)
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
