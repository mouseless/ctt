require "levenshtein"

module Ctt::Sheets
  struct Naming
    CUSTOM_PREFIX = "--"

    HINT_DISTANCE = 2

    @@ids = {} of String => Int32
    @@written = {} of String => Int32
    @@kebabs = {} of String => String

    def initialize(@name : String)
    end

    def kebab : String
      @@kebabs[@name] ||= @name.gsub(/(?<=[a-z0-9])([A-Z])/, "-\\1").gsub(/(?<=[A-Z])([A-Z][a-z])/, "-\\1").downcase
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
