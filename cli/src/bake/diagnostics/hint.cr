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
    def self.unknown_node_type(node_type : String, node_types : Array(String)) : String
      text = "unknown node type '#{node_type}'"
      hint = self.for(node_type, node_types)
      return text + hint if node_types.empty?

      listed = listed(node_type, node_types)
      hint.empty? ? "#{text}; the #{listed}" : "#{text}#{hint} The #{listed}"
    end

    # "schema's node types are a, b and c"; past `LISTED_NODE_TYPES`, the
    # closest to `node_type`, a tie kept in the schema's order.
    private def self.listed(node_type : String, node_types : Array(String)) : String
      return "schema's only node type is #{node_types.first}" if node_types.size == 1
      return "schema's node types are #{joined(node_types)}" if node_types.size <= LISTED_NODE_TYPES

      closest = node_types.each_with_index.to_a.sort_by { |name, index| {Levenshtein.distance(node_type, name), index} }

      "closest node types are #{joined(closest.first(LISTED_NODE_TYPES).map(&.[0]))} (#{node_types.size} in all)"
    end

    private def self.joined(names : Array(String)) : String
      "#{names[...-1].join(", ")} and #{names.last}"
    end
  end
end
