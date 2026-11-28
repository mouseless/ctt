require "./registered_parser"

module Ctt::Parsing
  class TokenParser
    include RegisteredParser

    SEPARATOR = "--"

    def name : Token
      cursor.expect(TokenKind::Name, "a name")
    end

    def number_in_range(token : Token) : Token
      return token unless token.kind.number?
      raise LeadingZeroError.new(token.position, token.text) if token.text.lchop('-').matches?(/\A0\d/)
      return token if token.text.includes?('.') || token.text.to_i64?

      raise NumberRangeError.new(token.position, token.text)
    end

    def attribute_name(name : Token) : Token
      raise AttributeDashesError.new(name.position) if name.keyword.try(&.includes?(SEPARATOR))

      name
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
