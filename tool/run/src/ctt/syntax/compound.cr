module Ctt::Syntax
  struct Compound
    def matches?(node : Trees::Node) : Bool
      simple_selectors.all? { |simple_selector| matched?(simple_selector, node) }
    end

    def failure(node : Trees::Node) : Selectors::Miss?
      simple_selector = simple_selectors.find { |simple_selector| !matched?(simple_selector, node) } || return nil
      match_node = find_match_node(simple_selector, node) || return simple_selector.sourceless

      simple_selector.failure(match_node)
    end

    private def matched?(simple_selector : Selectors::SimpleSelector, node : Trees::Node) : Bool
      match_node = find_match_node(simple_selector, node) || return false

      simple_selector.matches?(match_node)
    end

    private def find_match_node(simple_selector : Selectors::SimpleSelector, node : Trees::Node) : Trees::Node?
      on_node = simple_selector.is_a?(Selectors::RootSelector | Selectors::ItemSelector) ||
                simple_selector.is_a?(Selectors::TypeSelector) && !simple_selector.pseudo?

      on_node ? node : node.match_node
    end

    def any_type? : Bool
      typed = simple_selectors.any? { |selector| selector.is_a?(Selectors::TypeSelector) && !selector.pseudo? }
      root? || !typed
    end
  end
end
