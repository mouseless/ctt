module Ctt::Syntax
  record PseudoNode,
    name : String,
    position : Position,
    simple_selectors : Array(Selectors::SimpleSelector) = [] of Selectors::SimpleSelector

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
      pseudo_node.try do |part|
        io << "::" << part.name
        next if part.simple_selectors.empty?

        io << '('
        part.simple_selectors.each(&.to_s(io))
        io << ')'
      end
    end
  end
end
