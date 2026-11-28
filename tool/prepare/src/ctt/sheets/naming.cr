module Ctt::Sheets
  struct Naming
    WORDS = {Schemas::Schema::TYPE_LIST => "list", Schemas::Schema::TYPE_HASH => "hash"}

    HINT_NODE_TYPES = 5

    @@camels = {} of String => String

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

    def same?(other : String) : Bool
      @name == other || id == other.naming.id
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

    def pascal : String
      @name.split(Schemas::Schema::NAME_NESTED, remove_empty: true).join(Schemas::Schema::NAME_NESTED) do |word|
        word.split('-', remove_empty: true).map(&.capitalize).join
      end
    end
  end
end
