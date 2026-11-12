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
  record Compound, simple_selectors : Array(Selectors::SimpleSelector), position : Position,
    pseudo_node : PseudoNode? = nil, combinator : Combinator = Descendant.new, ampersand : Position? = nil do
    def matches?(node : Domain::Node) : Bool
      simple_selectors.all?(&.matches?(node))
    end

    def failed_simple_selector(node : Domain::Node) : Selectors::SimpleSelector?
      simple_selectors.find { |simple_selector| !simple_selector.matches?(node) }
    end

    def to_s(io : IO) : Nil
      io << '*' if simple_selectors.all?(Selectors::ItemSelector)
      simple_selectors.each(&.to_s(io))
      pseudo_node.try { |part| io << "::" << part.name }
    end
  end
end
