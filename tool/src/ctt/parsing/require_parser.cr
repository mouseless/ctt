require "./token_nonterminals"
require "./registered_parser"

module Ctt::Parsing
  # `@require "./base";`
  class RequireParser
    include RegisteredParser
    include TokenNonterminals

    def parse : Syntax::Require
      cursor.advance
      path = read_path
      recovery.keeping { cursor.expect(TokenKind::Semicolon) }

      Syntax::Require.new(path.text, path.position)
    end
  end
end
