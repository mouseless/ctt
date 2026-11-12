require "levenshtein"

module Bake::Diagnostics
  module Hint
    DISTANCE = 2
    # Node types an unknown node type's message lists, at most.
    LISTED_NODE_TYPES = 5

    # "; did you mean 'table'?" when a candidate is close enough, else "".
    def self.for(name : String, candidates : Enumerable(String)) : String
      match = Levenshtein.find(name, candidates.to_a, DISTANCE)
      match ? "; did you mean '#{match}'?" : ""
    end

    # An unknown node type, with the schema's listed: a reader without the
    # schema learns them from one `bake check`. Past `LISTED_NODE_TYPES`, the
    # closest.
    def self.unknown_node_type(kind : String, kinds : Array(String)) : String
      text = "unknown node type '#{kind}'"
      hint = self.for(kind, kinds)
      return text + hint if kinds.empty?

      listed = listed(kind, kinds)
      hint.empty? ? "#{text}; the #{listed}" : "#{text}#{hint} The #{listed}"
    end

    # "schema's node types are a, b and c"; past `LISTED_NODE_TYPES`, the
    # closest to `kind`, a tie kept in the schema's order.
    private def self.listed(kind : String, kinds : Array(String)) : String
      return "schema's only node type is #{kinds.first}" if kinds.size == 1
      return "schema's node types are #{joined(kinds)}" if kinds.size <= LISTED_NODE_TYPES

      closest = kinds.each_with_index.to_a.sort_by { |name, index| {Levenshtein.distance(kind, name), index} }

      "closest node types are #{joined(closest.first(LISTED_NODE_TYPES).map(&.[0]))} (#{kinds.size} in all)"
    end

    private def self.joined(names : Array(String)) : String
      "#{names[...-1].join(", ")} and #{names.last}"
    end
  end
end
