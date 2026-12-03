module Ctt::Selectors
  struct NotSelector
    def matches?(node : Trees::Node) : Bool
      selectors.none?(&.matches?(node))
    end

    def failure(node : Trees::Node) : Miss
      matched = selectors.find!(&.matches?(node))

      Miss.new.text("expected ").value(to_s).text(" but ").value(matched.text).text(" matches")
    end
  end
end
