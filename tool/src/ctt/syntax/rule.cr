module Ctt::Syntax
  record Rule,
    selectors : Array(Selector),
    declarations : Array(Declaration),
    position : Position,
    reason : String?,
    orders : Array(OrderSpec),
    block : Bool = false,
    parents : Array(Selector) = [] of Selector,
    optional : Bool = false,
    only_nested : Bool = false do
    def text : String
      selectors.map(&.text).join(", ")
    end

    def matches?(node : Trees::Node) : Bool
      selectors.any?(&.matches?(node))
    end

    def tries_node_type?(node : Trees::Node) : Bool
      selectors.any? do |selector|
        selector.compounds.last.simple_selectors.select(Selectors::TypeSelector).all?(&.matches?(node))
      end
    end

    def reaches?(node : Trees::Node) : Bool
      tries_node_type?(node) && declarations.any? { |declaration| node.node_type.attribute_key(declaration.property) }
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
