module Ctt::Syntax
  struct Rule
    def matches?(node : Trees::Node) : Bool
      selectors.any?(&.matches?(node))
    end

    def computed? : Bool
      selectors.any?(&.computed?)
    end

    def matches?(node : Trees::Node, context : Functions::Context) : Bool
      selectors.any?(&.matches?(node, context))
    end

    def keeps?(node : Trees::Node, context : Functions::Context) : Bool
      kept = place || return true
      return true unless kept.entries || kept.kept

      kept.at(node, context).picks_any?(node.positions(kept.attribute))
    end

    def ampersand(node : Trees::Node, & : -> Functions::Context) : Trees::Node
      return node if parents.empty?

      context = yield
      bound = parents.map(&.bound(context))
      current = node.as(Trees::Node?)
      while current
        return current if bound.any?(&.matches?(current))

        current = current.owner
      end

      node
    end

    def misses(node : Trees::Node, context : Functions::Context) : Array({Int32, Selectors::Miss})
      judged = selectors.map(&.bound(context))
      if judged.any?(&.matches?(node))
        place = self.place
        key = place.try(&.key) if place.try(&.entries)
        return [] of {Int32, Selectors::Miss} if key.nil? || place.nil? || place.at(node, context).reaches?(node)

        miss = Selectors::Miss.new.text("expected an entry attached to ").value(key.to_s).text(" but it has none")
        return [{0, miss}]
      end

      judged.map_with_index { |selector, index| selector.failure(node).try { |miss| {index, miss} } }.compact
    end
  end
end
