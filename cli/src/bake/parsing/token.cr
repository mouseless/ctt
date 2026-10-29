module Bake::Parsing
  enum TokenKind
    Name
    Text
    LeftBrace
    RightBrace
    LeftParen
    RightParen
    LeftBracket
    RightBracket
    Colon
    DoubleColon
    Semicolon
    Comma
    Dot
    Hash
    Greater
    Star
    Ampersand
    Pipe
    Question
    Order
    Json
    EndOfFile
  end

  record Token, kind : TokenKind, text : String, position : Position, spaced : Bool, comment : String?
end
