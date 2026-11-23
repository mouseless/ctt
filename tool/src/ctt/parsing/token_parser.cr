require "./registered_parser"

module Ctt::Parsing
  class TokenParser
    include RegisteredParser

    def name : Token
      cursor.expect(TokenKind::Name, "a name")
    end

    def attached_name(marker : Token) : Token
      raise NameAfterMarkerError.new(cursor.current.position, marker.text) unless cursor.attached?(TokenKind::Name)

      cursor.advance
    end

    def number : Token
      cursor.expect(TokenKind::Number, "a number")
    end

    def string(expected : String) : Token
      cursor.expect(TokenKind::Text, expected)
    end
  end
end
