module Ctt::Syntax
  struct Selector
    def matches?(
      node : Trees::Node,
      from : Trees::Node? = nil,
    ) : Bool
      compounds.last.matches?(node) && unmatched(compounds.size - 1, node, from).nil?
    end

    def crosses? : Bool
      compounds.any?(&.combinator.is_a?(Cross))
    end

    def failure(node : Trees::Node) : Selectors::Miss?
      compounds.last.failure(node).try { |miss| return miss }

      at = unmatched(compounds.size - 1, node) || return nil
      target = at == 0 ? ROOT : compounds[at - 1].to_s

      miss(target, compounds[at].combinator)
    end

    private def miss(target : String, combinator : Descendant) : Selectors::Miss
      Selectors::Miss.new.text("expected an ancestor to match ").value(target).text(" but none does")
    end

    private def miss(target : String, combinator : Child) : Selectors::Miss
      Selectors::Miss.new.text("expected its parent to match ").value(target).text(" but it doesn't")
    end

    private def miss(target : String, combinator : Cross) : Selectors::Miss
      Selectors::Miss.new.text("expected ").value(target).text(" to point at it but it doesn't")
    end

    private def unmatched(
      index : Int32, node : Trees::Node,
      from : Trees::Node? = nil,
    ) : Int32?
      combinator = compounds[index].combinator
      return unmatched_root(node, combinator, from) if index == 0

      unmatched_before(index, node, combinator, from)
    end

    private def unmatched_root(node : Trees::Node, combinator : Child, from : Trees::Node?) : Int32?
      owner = node.owner
      owner.same?(from) || (from.nil? && owner.try(&.root?)) ? nil : 0
    end

    private def unmatched_root(
      node : Trees::Node,
      combinator : Descendant | Cross,
      from : Trees::Node?,
    ) : Int32?
      first = compounds.first
      return nil unless from && first.simple_selectors.empty? && first.pseudo_node

      node.same?(from) ? nil : 0
    end

    private def unmatched_before(
      index : Int32,
      node : Trees::Node,
      combinator : Descendant,
      from : Trees::Node?,
    ) : Int32?
      compound = compounds[index - 1]
      unmatched = index
      below = node
      while owner = below.owner
        if compound.matches?(owner) && holds?(compound, below)
          unmatched = unmatched(index - 1, owner, from)
          return nil unless unmatched
        end

        below = owner
      end

      unmatched
    end

    private def unmatched_before(
      index : Int32,
      node : Trees::Node,
      combinator : Child,
      from : Trees::Node?,
    ) : Int32?
      compound = compounds[index - 1]
      owner = node.owner
      return index unless owner && compound.matches?(owner) && holds?(compound, node)

      unmatched(index - 1, owner, from)
    end

    private def unmatched_before(
      index : Int32,
      node : Trees::Node,
      combinator : Cross,
      from : Trees::Node?,
    ) : Int32?
      compound = compounds[index - 1]
      unmatched = index
      part = compound.pseudo_node || return unmatched
      node.crossed_from(part.name).each do |referrer|
        next unless compound.matches?(referrer)

        unmatched = unmatched(index - 1, referrer, from)
        return nil unless unmatched
      end

      unmatched
    end

    private def holds?(compound : Compound, node : Trees::Node) : Bool
      part = compound.pseudo_node || return true

      held = node.attribute.try { |attribute| attribute.naming.same?(part.name) } || false
      return held if part.simple_selectors.empty?

      held && Syntax::Compound.new(part.simple_selectors, part.position).matches?(node)
    end

    ROOT = ":root"
  end
end
