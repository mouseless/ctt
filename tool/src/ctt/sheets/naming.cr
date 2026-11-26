require "levenshtein"

module Ctt::Sheets
  struct Naming
    CUSTOM_PREFIX = "--"
    WORDS         = {Schemas::Schema::TYPE_LIST => "list", Schemas::Schema::TYPE_HASH => "hash"}

    HINT_DISTANCE   = 2
    HINT_NODE_TYPES = 5

    @@ids = {} of String => Int32
    @@written = {} of String => Int32
    @@kebabs = {} of String => String
    @@camels = {} of String => String

    def initialize(@name : String)
    end

    def pascal : String
      @name.split('-', remove_empty: true).map(&.capitalize).join
    end

    def camel : String
      @@camels[@name] ||= begin
        pascal = self.pascal
        pascal.empty? ? pascal : pascal[0].downcase + pascal[1..]
      end
    end

    def article : String
      word = WORDS.fetch(@name, @name)
      "#{word.starts_with?(/[aeiou]/) ? "an" : "a"} #{word}"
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

    def same?(other : String) : Bool
      @name == other || id == other.naming.id
    end

    def selector_name : String
      kebab = self.kebab
      return kebab if kebab.matches?(/\A[a-z][a-z0-9-]*\z/) && kebab.naming.key == key

      "`#{@name}`"
    end

    def value_in(object : Hash(String, JSON::Any)) : JSON::Any?
      object[@name]? || object.find { |attribute_key, _| attribute_key.naming.id == id }.try(&.[1])
    end

    def hint(candidates : Enumerable(String)) : String
      match = Levenshtein.find(@name, candidates.to_a, HINT_DISTANCE)
      match ? "; did you mean '#{match}'?" : ""
    end

    def unknown_node_type(node_types : Array(String)) : String
      text = "unknown node type '#{@name}'"
      hint = self.hint(node_types)
      return text + hint if node_types.empty?

      listed = listed(node_types)
      hint.empty? ? "#{text}; the #{listed}" : "#{text}#{hint} The #{listed}"
    end

    private def listed(node_types : Array(String)) : String
      return "schema's only node type is #{node_types.first}" if node_types.size == 1
      return "schema's node types are #{joined(node_types)}" if node_types.size <= HINT_NODE_TYPES

      closest = node_types.each_with_index.to_a.sort_by { |name, index| {Levenshtein.distance(@name, name), index} }

      "closest node types are #{joined(closest.first(HINT_NODE_TYPES).map(&.[0]))} (#{node_types.size} in all)"
    end

    private def joined(names : Array(String)) : String
      "#{names[...-1].join(", ")} and #{names.last}"
    end
  end
end
