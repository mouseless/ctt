require "levenshtein"

module Ctt::Sheets
  struct Naming
    CUSTOM_PREFIX = "--"
    HINT_DISTANCE = 2
    NESTED        = "--"

    @@ids = {} of String => Int32
    @@written = {} of String => Int32
    @@kebabs = {} of String => String

    def initialize(@name : String)
    end

    def kebab : String
      @@kebabs[@name] ||= @name.split(NESTED).join(NESTED, &.wording.kebab)
    end

    def custom? : Bool
      @name.starts_with?(CUSTOM_PREFIX)
    end

    def key : String
      return @name if custom?

      kebab
    end

    @@recent = NameMemo(Int32, 1024).new

    def id : Int32
      @@recent.fetch(@name) { written_id }
    end

    private def written_id : Int32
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
