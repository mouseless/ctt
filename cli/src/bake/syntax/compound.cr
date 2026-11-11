module Bake::Syntax
  # `::name` at a compound's end: an attribute as a part of its node, as
  # inspect's selectors name the attribute asked about.
  record PseudoElement, name : String, position : Position

  # `child`: joined to the compound before by `>`, so that one must match
  # the node's owner, not any node above it. `ampersand`: where `&` stands
  # in it, if it does, for a nested rule's parent's selector.
  record Compound, filters : Array(Filters::Filter), position : Position, pseudo_element : PseudoElement? = nil,
    child : Bool = false, ampersand : Position? = nil do
    def matches?(node : Domain::Node) : Bool
      filters.all?(&.matches?(node))
    end

    def failed_filter(node : Domain::Node) : Filters::Filter?
      filters.find { |filter| !filter.matches?(node) }
    end

    def to_s(io : IO) : Nil
      io << '*' if filters.all?(Filters::ItemFilter)
      filters.each(&.to_s(io))
      pseudo_element.try { |part| io << "::" << part.name }
    end
  end
end
