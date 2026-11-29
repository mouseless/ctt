module Ctt::Syntax
  record PseudoNode, name : String, position : Position

  alias Combinator = Descendant | Child | Cross
  record Descendant
  record Child
  record Cross, position : Position

  record Compound,
    simple_selectors : Array(Selectors::SimpleSelector),
    position : Position,
    pseudo_node : PseudoNode? = nil,
    combinator : Combinator = Descendant.new,
    ampersand : Position? = nil do
    def to_s(io : IO) : Nil
      io << '*' if simple_selectors.all?(Selectors::ItemSelector)
      simple_selectors.each(&.to_s(io))
      pseudo_node.try { |part| io << "::" << part.name }
    end
  end
end
