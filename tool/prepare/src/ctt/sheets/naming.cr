module Ctt::Sheets
  struct Naming
    WORDS = {Schemas::Schema::TYPE_LIST => "list", Schemas::Schema::TYPE_HASH => "hash"}
    ROOT  = "the root"

    HINT_NODE_TYPES = 3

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

    def unknown_node_type(node_types : Array(String), families : Array(String) = [] of String) : String
      hinted = node_types + families
      family = Levenshtein.find(@name, hinted, HINT_DISTANCE).try { |match| families.includes?(match) }
      kind = family ? "node type or family" : "node type"

      unknown(kind, "node type", "node types", node_types, hinted)
    end

    def inline_tip(node_types : Enumerable(String), full : Bool = false) : String
      suffix = "#{Schemas::Schema::NAME_NESTED}#{@name}"
      inlines = node_types.select(&.ends_with?(suffix))
      forms = inlines.map { |inline| "'#{full ? inline : "#{inline.rchop(suffix)} #{@name}"}'" }
      return "" if forms.empty?

      " (tip: '#{@name}' is an inline type; write #{Ctt::Wording.listed(forms, "or")})"
    end

    def unknown_family(families : Array(String), kind : String) : String
      unknown(kind, "family", "families", families)
    end

    private def unknown(
      kind : String, one : String, many : String, names : Array(String),
      hinted : Array(String) = names,
    ) : String
      text = "unknown #{kind} '#{@name}'"
      hint = self.hint(hinted)
      return text + hint if names.empty?

      listed = listed(one, many, names)
      hint.empty? ? "#{text}; #{listed}" : "#{text}#{hint} #{listed[0].upcase}#{listed[1..]}"
    end

    private def listed(one : String, many : String, names : Array(String)) : String
      return "only #{one}: #{names.first}" if names.size == 1
      return "#{many}: #{Ctt::Wording.listed(names)}" if names.size <= HINT_NODE_TYPES

      closest = names.each_with_index.to_a.sort_by { |name, index| {Levenshtein.distance(@name, name), index} }

      listed = Ctt::Wording.listed(closest.first(HINT_NODE_TYPES).map(&.[0]))
      "closest of #{names.size} #{many}: #{listed}"
    end

    def pascal : String
      @name.split(Schemas::Schema::NAME_NESTED, remove_empty: true).join(Schemas::Schema::NAME_NESTED, &.wording.pascal)
    end
  end
end
