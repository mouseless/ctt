module Ctt::Parsing
  module OrderSyntax
    KEYWORD_DEFAULT  = "default"
    KEYWORD_GLOBAL   = "global"
    KEYWORD_OPTIONAL = "optional"
    PREFIX_ALLOW     = "allow-"

    PATTERN_WORD   = /\S+/
    PATTERN_OFFSET = /\A(absolutemin|absolutemax|min|max)?([+-]\d+)?\z/

    OFFSET_DIGITS = 12
  end
end
