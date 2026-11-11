module Bake::Syntax
  # `orders`: those around it, a parent rule's and a node's, then its own,
  # each taking the parts it leaves out from the one before. `block`: a
  # node's `{ ... }`, giving the node its block builds, its ID included.
  record Rule, selectors : Array(Selector), declarations : Array(Declaration), position : Position, reason : String?,
    orders : Array(OrderSpec), block : Bool = false do
    def text : String
      selectors.map(&.text).join(", ")
    end

    # Where the rule ends: its selectors' last `::name`, if any.
    def pseudo_element : PseudoElement?
      selectors.first.compounds.last.pseudo_element
    end

    def matches?(node : Domain::Node) : Bool
      selectors.any?(&.matches?(node))
    end

    # Each selector of a list is its own path, so each one that misses says
    # why, with its index in the list. A rule that matches has no misses.
    def misses(node : Domain::Node) : Array({Int32, Filters::Miss})
      return [] of {Int32, Filters::Miss} if matches?(node)

      selectors.map_with_index { |selector, index| selector.failure(node).try { |miss| {index, miss} } }.compact
    end
  end
end
