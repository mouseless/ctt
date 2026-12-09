module Ctt::Syntax
  record PseudoNode,
    name : String,
    position : Position,
    simple_selectors : Array(Selectors::SimpleSelector) = [] of Selectors::SimpleSelector

  alias Combinator = Descendant | Child | Cross | Sibling
  record Descendant
  record Child
  record Cross, position : Position
  record Sibling, position : Position

  record Compound,
    simple_selectors : Array(Selectors::SimpleSelector),
    position : Position,
    pseudo_node : PseudoNode? = nil,
    combinator : Combinator = Descendant.new,
    ampersand : Position? = nil do
    def scope? : Bool
      simple_selectors.any?(Selectors::ScopeSelector)
    end

    def scoping? : Bool
      simple_selectors.any? do |simple_selector|
        simple_selector.is_a?(Selectors::ScopeSelector | Selectors::LogicalSelector | Selectors::ItemsSelector)
      end
    end

    def undefaulted : Compound
      copy_with(simple_selectors: simple_selectors.map do |simple|
        item = simple.as?(Selectors::ItemSelector)
        item && item.default ? Selectors::ItemSelector.new(item.position).as(Selectors::SimpleSelector) : simple
      end)
    end

    def at_top : Compound
      return self unless scoping?

      copy_with(simple_selectors: simple_selectors.map do |simple_selector|
        case simple_selector
        when Selectors::ScopeSelector
          root = Selectors::RootSelector.new(Selectors::ScopeSelector::NAME, simple_selector.position)
          root.as(Selectors::SimpleSelector)
        when Selectors::LogicalSelector, Selectors::ItemsSelector
          simple_selector.scoped.as(Selectors::SimpleSelector)
        else
          simple_selector
        end
      end)
    end

    def computed? : Bool
      simple_selectors.any?(&.computed?) || pseudo_node.try(&.simple_selectors.any?(&.computed?)) || false
    end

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
