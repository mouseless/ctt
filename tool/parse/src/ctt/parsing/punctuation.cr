module Ctt::Parsing
  module Punctuation
    TABLE = {
      "::" => TokenKind::DoubleColon,
      "->" => TokenKind::Arrow,
      ":"  => TokenKind::Colon,
      "{"  => TokenKind::LeftBrace,
      "}"  => TokenKind::RightBrace,
      "("  => TokenKind::LeftParen,
      ")"  => TokenKind::RightParen,
      "["  => TokenKind::LeftBracket,
      "]"  => TokenKind::RightBracket,
      ";"  => TokenKind::Semicolon,
      ","  => TokenKind::Comma,
      "."  => TokenKind::Dot,
      ".." => TokenKind::DotDot,
      "#"  => TokenKind::Hash,
      ">"  => TokenKind::Greater,
      ">=" => TokenKind::GreaterEqual,
      "<"  => TokenKind::Less,
      "<=" => TokenKind::LessEqual,
      "*"  => TokenKind::Star,
      "+"  => TokenKind::Plus,
      "&"  => TokenKind::Ampersand,
      "?"  => TokenKind::Question,
      "|"  => TokenKind::Pipe,
      "~"  => TokenKind::Tilde,
      "="  => TokenKind::Equal,
      "^=" => TokenKind::PrefixEqual,
      "$=" => TokenKind::SuffixEqual,
      "*=" => TokenKind::SubstringEqual,
      "~=" => TokenKind::IncludesEqual,
    }

    LONGEST_FIRST = TABLE.keys.sort_by { |text| -text.size }
    TEXTS         = TABLE.invert
  end
end
