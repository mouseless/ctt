module Ctt::Syntax
  record PseudoNode, name : String, position : Position

  alias Combinator = Descendant | Child | Cross
  record Descendant
  record Child
  record Cross

  record Compound,
    simple_selectors : Array(Selectors::SimpleSelector),
    position : Position,
    pseudo_node : PseudoNode? = nil,
    combinator : Combinator = Descendant.new,
    ampersand : Position? = nil do
    def matches?(node : Trees::Node) : Bool
      simple_selectors.all?(&.matches?(node))
    end

    def root? : Bool
      simple_selectors.any?(Selectors::RootSelector)
    end

    def any_type? : Bool
      root? || simple_selectors.none? { |simple_selector| simple_selector.is_a?(Selectors::TypeSelector) && !simple_selector.pseudo? }
    end

    def find(kind : T.class) : T? forall T
      simple_selectors.each { |simple_selector| return simple_selector if simple_selector.is_a?(T) }
    end

    def failed_simple_selector(node : Trees::Node) : Selectors::SimpleSelector?
      simple_selectors.find { |simple_selector| !simple_selector.matches?(node) }
    end

    def to_s(io : IO) : Nil
      io << '*' if simple_selectors.all?(Selectors::ItemSelector)
      simple_selectors.each(&.to_s(io))
      pseudo_node.try { |part| io << "::" << part.name }
    end
  end
end
