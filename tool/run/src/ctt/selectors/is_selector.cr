module Ctt::Selectors
  class IsSelector
    def matches?(node : Trees::Node) : Bool
      selectors.any?(&.matches?(node))
    end

    def key_at?(key : String, node : Trees::Node?, place : {Int32, Int32}? = nil) : Bool
      !target? && selectors.any?(&.key?(key, node, place))
    end

    def failure(node : Trees::Node) : Miss
      Miss.new.text("expected ").value(to_s).text(" but none of its #{listed} matches")
    end

    def key_failure(key : String) : Miss
      Miss.new.text("expected ").value(to_s).text(" but none of its #{listed} matches the entry ").value(key)
    end
  end
end
