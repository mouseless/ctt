module Ctt::Syntax
  # `orders`: those around it, a parent rule's and a node's, then its own,
  # each taking the parts it leaves out from the one before. `block`: a
  # node's `{ ... }`, giving the node its block builds, its ID included.
  # `parents`: a nested rule's parent rule's selectors, for `&`. `optional`:
  # `!optional` on it or around it, an at-rule or a parent rule, so it may
  # miss.
  record Rule, selectors : Array(Selector), declarations : Array(Declaration), position : Position, reason : String?,
    orders : Array(OrderSpec), block : Bool = false, parents : Array(Selector) = [] of Selector,
    optional : Bool = false do
    def text : String
      selectors.map(&.text).join(", ")
    end

    def matches?(node : Domain::Node) : Bool
      selectors.any?(&.matches?(node))
    end

    # Whether a selector of the rule names the node's type, or none.
    def tries_node_type?(node : Domain::Node) : Bool
      selectors.any? do |selector|
        selector.compounds.last.simple_selectors.select(Selectors::TypeSelector).all?(&.matches?(node))
      end
    end

    def reaches?(node : Domain::Node) : Bool
      tries_node_type?(node) && declarations.any? { |declaration| node.node_type.field(declaration.property) }
    end

    # The node `&` stands for on `node`: the nearest of it and its owners the
    # parent rule matches, or `node` itself outside a nested rule.
    def ampersand(node : Domain::Node) : Domain::Node
      return node if parents.empty?

      current = node.as(Domain::Node?)
      while current
        return current if parents.any?(&.matches?(current))

        current = current.owner
      end

      node
    end

    # Each selector of a list is its own path, so each one that misses says
    # why, with its index in the list.
    def misses(node : Domain::Node) : Array({Int32, Selectors::Miss})
      return [] of {Int32, Selectors::Miss} if matches?(node)

      selectors.map_with_index { |selector, index| selector.failure(node).try { |miss| {index, miss} } }.compact
    end
  end
end
