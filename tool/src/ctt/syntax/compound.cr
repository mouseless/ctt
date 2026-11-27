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
      simple_selectors.all? { |simple_selector| matched?(simple_selector, node) }
    end

    def root? : Bool
      simple_selectors.any?(Selectors::RootSelector)
    end

    def any_type? : Bool
      typed = simple_selectors.any? { |selector| selector.is_a?(Selectors::TypeSelector) && !selector.pseudo? }
      root? || !typed
    end

    def find(kind : T.class) : T? forall T
      simple_selectors.each { |simple_selector| return simple_selector if simple_selector.is_a?(T) }
    end

    def failed_simple_selector(node : Trees::Node) : Selectors::SimpleSelector?
      simple_selectors.find { |simple_selector| !matched?(simple_selector, node) }
    end

    private def matched?(simple_selector : Selectors::SimpleSelector, node : Trees::Node) : Bool
      match_node = find_match_node(simple_selector, node) || return false

      simple_selector.matches?(match_node)
    end

    private def find_match_node(simple_selector : Selectors::SimpleSelector, node : Trees::Node) : Trees::Node?
      on_node = simple_selector.is_a?(Selectors::TypeSelector | Selectors::RootSelector | Selectors::ItemSelector)

      on_node ? node : node.match_node
    end

    def to_s(io : IO) : Nil
      io << '*' if simple_selectors.all?(Selectors::ItemSelector)
      simple_selectors.each(&.to_s(io))
      pseudo_node.try { |part| io << "::" << part.name }
    end
  end
end
