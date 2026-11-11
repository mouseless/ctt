require "levenshtein"

module Bake::Diagnostics
  module Hint
    DISTANCE = 2
    # Kinds an unknown kind's message lists, at most.
    LISTED_KINDS = 5

    # "; did you mean 'table'?" when a candidate is close enough, else "".
    def self.for(name : String, candidates : Enumerable(String)) : String
      match = Levenshtein.find(name, candidates.to_a, DISTANCE)
      match ? "; did you mean '#{match}'?" : ""
    end

    # An unknown kind, with the schema's kinds listed: a reader without the
    # schema learns them from one `bake check`. Past `LISTED_KINDS`, the
    # closest.
    def self.unknown_kind(kind : String, kinds : Array(String)) : String
      text = "unknown kind '#{kind}'"
      hint = self.for(kind, kinds)
      return text + hint if kinds.empty?

      listed = listed(kind, kinds)
      hint.empty? ? "#{text}; the #{listed}" : "#{text}#{hint} The #{listed}"
    end

    # "schema's kinds are a, b and c"; past `LISTED_KINDS`, the closest to
    # `kind`, a tie kept in the schema's order.
    private def self.listed(kind : String, kinds : Array(String)) : String
      return "schema's only kind is #{kinds.first}" if kinds.size == 1
      return "schema's kinds are #{joined(kinds)}" if kinds.size <= LISTED_KINDS

      closest = kinds.each_with_index.to_a.sort_by { |name, index| {Levenshtein.distance(kind, name), index} }

      "closest kinds are #{joined(closest.first(LISTED_KINDS).map(&.[0]))} (#{kinds.size} in all)"
    end

    private def self.joined(names : Array(String)) : String
      "#{names[...-1].join(", ")} and #{names.last}"
    end
  end
end
