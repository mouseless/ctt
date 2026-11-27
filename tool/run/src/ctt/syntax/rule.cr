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
      return [] of {Int32, Selectors::Miss} if matches?(node)

      selectors.map_with_index { |selector, index| selector.failure(node).try { |miss| {index, miss} } }.compact
    end
  end
end
