module Ctt::Parsing
  enum TokenKind
    Name
    AtKeyword
    Text
    CustomAttribute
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
    Plus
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

  record Token,
    kind : TokenKind,
    text : String,
    position : Position,
    spaced : Bool,
    comment : String?,
    exact : Bool = false do
    def keyword : String?
      text if kind.name? && !exact
    end
  end
end
