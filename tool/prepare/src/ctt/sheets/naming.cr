module Ctt::Sheets
  struct Naming
    WORDS = {Schemas::Schema::TYPE_LIST => "list", Schemas::Schema::TYPE_HASH => "hash"}
    ROOT  = "the root"

    HINT_NODE_TYPES = 5

    @@camels = {} of String => String

    def camel : String
      @@camels[@name] ||= begin
        first, *rest = @name.split(Schemas::Schema::NAME_NESTED)
        [first.wording.camel, *rest.map(&.wording.pascal)].join(Schemas::Schema::NAME_NESTED)
      end
    end

    def article : String
      WORDS.fetch(@name, @name).wording.article
    end

    def shown_node : String
      @name == Schemas::Schema::ROOT_NAME ? ROOT : article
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
      return "schema's node types are #{Ctt::Wording.listed(node_types)}" if node_types.size <= HINT_NODE_TYPES

      closest = node_types.each_with_index.to_a.sort_by { |name, index| {Levenshtein.distance(@name, name), index} }

      listed = Ctt::Wording.listed(closest.first(HINT_NODE_TYPES).map(&.[0]))
      "closest node types are #{listed} (#{node_types.size} in all)"
    end

    def pascal : String
      @name.split(Schemas::Schema::NAME_NESTED, remove_empty: true).join(Schemas::Schema::NAME_NESTED, &.wording.pascal)
    end
  end
end
