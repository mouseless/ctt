module Ctt::Parsing
  module Symbols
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
    # Each kind's text, as a message quotes it.
    TEXTS = TABLE.invert

    def self.longest(chars : Array(Char), index : Int32) : String?
      LONGEST_FIRST.find do |text|
        text.each_char.with_index.all? { |char, offset| chars[index + offset]? == char }
      end
    end
  end
end
