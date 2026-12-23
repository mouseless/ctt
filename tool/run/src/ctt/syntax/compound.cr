module Ctt::Syntax
  struct Compound
    def bound(context : Functions::Context) : Compound
      return self unless computed?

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

    def matches?(node : Trees::Node, context : Functions::Context) : Bool
      simple_selectors.all? { |simple_selector| matched?(simple_selector.bound(context), node) }
    end

    def holds?(node : Trees::Node) : Bool
      part = pseudo_node || return true

      held = node.attribute.try { |attribute| attribute.naming.same?(part.name) } || false
      return held if part.simple_selectors.empty?

      held && Compound.new(part.simple_selectors, part.position).matches?(node)
    end

    def key?(key : String, node : Trees::Node? = nil, place : {Int32, Int32}? = nil) : Bool
      simple_selectors.all?(&.key_at?(key, node, place))
    end

    def failure(node : Trees::Node) : Selectors::Miss?
      simple_selector = simple_selectors.find { |simple_selector| !matched?(simple_selector, node) } || return nil
      simple_selector = simple_selector.at(node.match_node || node)
      match_node = simple_selector.match_node(node)
      unless match_node
        return attached_key(node).try { |key| simple_selector.key_failure(key) } || simple_selector.sourceless
      end

      simple_selector.failure(match_node)
    end

    private def matched?(simple_selector : Selectors::SimpleSelector, node : Trees::Node) : Bool
      simple_selector = simple_selector.at(node.match_node || node)
      match_node = simple_selector.match_node(node)
      return simple_selector.matches?(match_node) if match_node

      key = attached_key(node)
      return simple_selector.key_at?(key, node) if key

      simple_selector.sourceless_match?
    end

    private def attached_key(node : Trees::Node) : String?
      node.attachment.try(&.held_key)
    end

    def any_type? : Bool
      typed = simple_selectors.any?(&.node_type_name)
      root? || !typed
    end
  end
end
