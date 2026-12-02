require "levenshtein"

module Ctt::Sheets
  struct Naming
    CUSTOM_PREFIX = "--"
    HINT_DISTANCE = 2
    KEBAB_ROOM    = 4

    @@ids = {} of String => Int32
    @@written = {} of String => Int32
    @@kebabs = {} of String => String

    def initialize(@name : String)
    end

    def kebab : String
      @@kebabs[@name] ||= kebabed
    end

    private def kebabed : String
      String.build(@name.bytesize + KEBAB_ROOM) do |io|
        previous = '\0'
        @name.each_char_with_index do |char, at|
          if char.ascii_uppercase?
            after_word = previous.ascii_lowercase? || previous.ascii_number?
            word_after_capitals = previous.ascii_uppercase? && @name[at + 1]?.try(&.ascii_lowercase?)
            io << '-' if after_word || word_after_capitals
          end

          io << char
          previous = char
        end
      end.downcase
    end

    def custom? : Bool
      @name.starts_with?(CUSTOM_PREFIX)
    end

    def key : String
      return @name if custom?

      kebab
    end

    def id : Int32
      @@written[@name] ||= begin
        key = self.key
        @@ids[key] ||= @@ids.size
      end
    end

    def hint(candidates : Enumerable(String)) : String
      match = Levenshtein.find(@name, candidates.to_a, HINT_DISTANCE)
      match ? "; did you mean '#{match}'?" : ""
    end
  end
end
