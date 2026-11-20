require "./registered_parser"

module Ctt::Parsing
  # The grammar's tokens a parser expects next: `NAME`, `NUMBER` and
  # `STRING`, each failing as a syntax error on anything else.
  class TokenParser
    include RegisteredParser

    def name : Token
      cursor.expect(TokenKind::Name, "a name")
    end

    # `.x`, `#x` or `::x`: the name right after its marker.
    def attached_name(marker : Token) : Token
      raise NameAfterMarkerError.new(cursor.current.position, marker.text) unless cursor.attached?(TokenKind::Name)

      cursor.advance
    end

    def number : Token
      cursor.expect(TokenKind::Number, "a number")
    end

    # `expected` says what the string stands for, "a path in quotes".
    def string(expected : String) : Token
      cursor.expect(TokenKind::Text, expected)
    end
  end
end
