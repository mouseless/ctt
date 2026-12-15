module Ctt::Selectors
  struct NotSelector
    def matches?(node : Trees::Node) : Bool
      selectors.none?(&.matches?(node))
    end

    def key?(key : String) : Bool
      key_at?(key, nil)
    end

    def key_at?(key : String, node : Trees::Node?) : Bool
      !target? && selectors.none?(&.key?(key, node))
    end

    def failure(node : Trees::Node) : Miss
      matched = selectors.find!(&.matches?(node))

      Miss.new.text("expected ").value(to_s).text(" but ").value(matched.text).text(" matches")
    end

    def key_failure(key : String) : Miss
      miss = Miss.new.text("expected ").value(to_s)
      matched = selectors.find(&.key?(key)) || return miss.text(" but it matches the entry ").value(key)

      miss.text(" but ").value(matched.text).text(" matches the entry ").value(key)
    end
  end
end
