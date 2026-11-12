module Bake::Syntax
  # `::name` at a compound's end: an attribute as a part of its node, as
  # inspect's selectors name the attribute asked about.
  record PseudoNode, name : String, position : Position

  # How a compound joins the one before it, each a record of its own, so
  # matching handles each by an overload of its own.
  alias Combinator = Descendant | Child | Cross
  # A space: the compound before matches any owner above the node.
  record Descendant
  # `>`: the compound before matches the node's owner.
  record Child
  # `->`: the node is one the compound before's ref points at.
  record Cross

  # `combinator`: how it joins the compound before; opening a selector,
  # `>` steps from the root. `ampersand`: where `&` stands in it, if it
  # does, for a nested rule's parent's selector.
  record Compound, filters : Array(Selectors::SimpleSelector), position : Position, pseudo_node : PseudoNode? = nil,
    combinator : Combinator = Descendant.new, ampersand : Position? = nil do
    def matches?(node : Domain::Node) : Bool
      filters.all?(&.matches?(node))
    end

    def failed_filter(node : Domain::Node) : Selectors::SimpleSelector?
      filters.find { |filter| !filter.matches?(node) }
    end

    def to_s(io : IO) : Nil
      io << '*' if filters.all?(Selectors::ItemSelector)
      filters.each(&.to_s(io))
      pseudo_node.try { |part| io << "::" << part.name }
    end
  end
end
