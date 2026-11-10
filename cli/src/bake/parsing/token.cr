module Bake::Parsing
  enum TokenKind
    Name
    AtKeyword
    Text
    Template
    CustomProperty
    Number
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
    DotDot
    Hash
    Greater
    GreaterEqual
    Less
    LessEqual
    Star
    Ampersand
    Question
    Tilde
    Equal
    PrefixEqual
    SuffixEqual
    SubstringEqual
    Order
    Json
    EndOfFile
  end

  record Token, kind : TokenKind, text : String, position : Position, spaced : Bool, comment : String?
end
