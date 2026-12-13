module Ctt::Selectors
  struct IsSelector
    def matches?(node : Trees::Node) : Bool
      selectors.any?(&.matches?(node))
    end

    def failure(node : Trees::Node) : Miss
      Miss.new.text("expected ").value(to_s).text(" but none of its #{listed} matches")
    end
  end
end
