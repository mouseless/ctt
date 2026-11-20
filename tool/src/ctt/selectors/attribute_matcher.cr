module Ctt::Selectors
  # How an attribute selector compares, as `[name$="x"]` writes it; matching
  # branches on it per candidate, so it's an enum, its text only for parsing
  # and messages.
  enum AttributeMatcher
    Equal
    Prefix
    Suffix
    Substring
    Includes

    def self.from_text?(text : String) : AttributeMatcher?
      values.find { |matcher| matcher.text == text }
    end

    def text : String
      case self
      in .equal?     then "="
      in .prefix?    then "^="
      in .suffix?    then "$="
      in .substring? then "*="
      in .includes?  then "~="
      end
    end

    def to_s(io : IO) : Nil
      io << text
    end
  end
end
