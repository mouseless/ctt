module Ctt::Syntax
  struct Compound
    def bound(context : Functions::Context) : Compound
      copy_with(
        simple_selectors: simple_selectors.map(&.bound(context)),
        pseudo_node: pseudo_node.try do |part|
          part.copy_with(simple_selectors: part.simple_selectors.map(&.bound(context)))
        end,
      )
    end

    def structural : Compound
      copy_with(
        simple_selectors: simple_selectors.reject(&.computed?),
        pseudo_node: pseudo_node.try do |part|
          part.copy_with(simple_selectors: part.simple_selectors.reject(&.computed?))
        end,
      )
    end

    def matches?(node : Trees::Node) : Bool
      simple_selectors.all? { |simple_selector| matched?(simple_selector, node) }
    end

    def holds?(node : Trees::Node) : Bool
      part = pseudo_node || return true

      held = node.attribute.try { |attribute| attribute.naming.same?(part.name) } || false
      return held if part.simple_selectors.empty?

      held && Compound.new(part.simple_selectors, part.position).matches?(node)
    end

    def failure(node : Trees::Node) : Selectors::Miss?
      simple_selector = simple_selectors.find { |simple_selector| !matched?(simple_selector, node) } || return nil
      simple_selector = simple_selector.at(node.match_node || node)
      entry_key(simple_selector, node).try { |key| return simple_selector.as(Selectors::IdSelector).entry_failure(key) }
      match_node = simple_selector.match_node(node) || return simple_selector.sourceless

      simple_selector.failure(match_node)
    end

    private def matched?(simple_selector : Selectors::SimpleSelector, node : Trees::Node) : Bool
      simple_selector = simple_selector.at(node.match_node || node)
      entry_key(simple_selector, node).try { |key| return simple_selector.as(Selectors::IdSelector).key?(key) }
      match_node = simple_selector.match_node(node) || return false

      simple_selector.matches?(match_node)
    end

    private def entry_key(simple_selector : Selectors::SimpleSelector, node : Trees::Node) : String?
      return nil unless simple_selector.is_a?(Selectors::IdSelector) && node.match_node.nil?

      node.attachment.try(&.entry).try(&.[0])
    end

    def any_type? : Bool
      typed = simple_selectors.any?(&.node_type_name)
      root? || !typed
    end
  end
end
