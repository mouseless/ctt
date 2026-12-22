require "./registered_parser"

module Ctt::Parsing
  class OptionsParser
    include RegisteredParser

    def parse : Array(Syntax::Declaration)
      recovery.collected(cursor.expect(TokenKind::LeftBrace)) { @parsers.declaration.parse }
    end
  end
end
