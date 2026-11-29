module Ctt::Syntax
  struct Rule
    def matches?(node : Trees::Node) : Bool
      selectors.any?(&.matches?(node))
    end

    def ampersand(node : Trees::Node) : Trees::Node
      return node if parents.empty?

      current = node.as(Trees::Node?)
      while current
        return current if parents.any?(&.matches?(current))

        current = current.owner
      end

      node
    end

    def misses(node : Trees::Node) : Array({Int32, Selectors::Miss})
      if matches?(node)
        place = declarations.first?.try(&.place)
        key = place.try(&.key) if place.try(&.entries)
        return [] of {Int32, Selectors::Miss} if key.nil? || place.nil? || place.reaches?(node)

        return [{0, Selectors::Miss.new.text("expected an entry attached to ").value(key.to_s).text(" but it has none")}]
      end

      selectors.map_with_index { |selector, index| selector.failure(node).try { |miss| {index, miss} } }.compact
    end
  end
end
