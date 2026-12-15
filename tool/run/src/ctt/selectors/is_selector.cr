module Ctt::Selectors
  struct IsSelector
    def matches?(node : Trees::Node) : Bool
      selectors.any?(&.matches?(node))
    end

    def key?(key : String) : Bool
      key_at?(key, nil)
    end

    def key_at?(key : String, node : Trees::Node?) : Bool
      !target? && selectors.any?(&.key?(key, node))
    end

    def failure(node : Trees::Node) : Miss
      Miss.new.text("expected ").value(to_s).text(" but none of its #{listed} matches")
    end

    def key_failure(key : String) : Miss
      Miss.new.text("expected ").value(to_s).text(" but none of its #{listed} matches the entry ").value(key)
    end
  end
end
