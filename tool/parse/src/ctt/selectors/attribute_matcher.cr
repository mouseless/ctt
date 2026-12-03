module Ctt::Selectors
  enum AttributeMatcher
    Equal
    Prefix
    Suffix
    Substring
    Includes
    Less
    LessOrEqual
    Greater
    GreaterOrEqual

    def self.from_text?(text : String) : AttributeMatcher?
      values.find { |matcher| matcher.text == text }
    end

    def text : String
      case self
      in .equal?            then "="
      in .prefix?           then "^="
      in .suffix?           then "$="
      in .substring?        then "*="
      in .includes?         then "~="
      in .less?             then "<"
      in .less_or_equal?    then "<="
      in .greater?          then ">"
      in .greater_or_equal? then ">="
      end
    end

    def to_s(io : IO) : Nil
      io << text
    end
  end
end
