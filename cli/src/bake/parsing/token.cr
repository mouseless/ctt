module Bake::Parsing
  enum TokenKind
    Name
    AtKeyword
    Text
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
    Arrow
    GreaterEqual
    Less
    LessEqual
    Star
    Ampersand
    Question
    Pipe
    Tilde
    Equal
    PrefixEqual
    SuffixEqual
    SubstringEqual
    IncludesEqual
    Order
    Json
    EndOfFile
  end

  # `exact`: a name written in backticks, matched as the tree writes it.
  record Token, kind : TokenKind, text : String, position : Position, spaced : Bool, comment : String?,
    exact : Bool = false
end
