module Ctt::Syntax
  struct Selector
    def matches?(
      node : Trees::Node,
      from : Trees::Node? = nil,
    ) : Bool
      compounds.last.matches?(node) && unmatched(compounds.size - 1, node, from).nil?
    end

    def bound(context : Functions::Context) : Selector
      return self unless computed?

      copy_with(compounds: compounds.map(&.bound(context)))
    end

    def matches?(node : Trees::Node, context : Functions::Context) : Bool
      return matches?(node) unless computed?

      last = compounds.last.bound(context)
      return false unless last.matches?(node)
      return unmatched(0, node).nil? if compounds.size == 1

      bound = compounds.map_with_index { |compound, at| at == compounds.size - 1 ? last : compound.bound(context) }
      copy_with(compounds: bound).placed?(node)
    end

    protected def placed?(node : Trees::Node) : Bool
      unmatched(compounds.size - 1, node).nil?
    end

    def structural : Selector
      return self unless computed?

      copy_with(compounds: compounds.map(&.structural))
    end

    def crosses? : Bool
      compounds.any?(&.combinator.is_a?(Cross))
    end

    def key?(key : String, node : Trees::Node? = nil) : Bool
      return false unless compounds.size == 1

      compound = compounds.first
      compound.pseudo_node.nil? && compound.key?(key, node)
    end

    def failure(node : Trees::Node) : Selectors::Miss?
      compounds.last.failure(node).try { |miss| return miss }

      tried = [] of {Int32, Trees::Node}
      at = unmatched(compounds.size - 1, node, tried: tried) || return nil
      target = at == 0 ? ROOT : compounds[at - 1].to_s
      unplaced(at, node, target).try { |miss| return miss }
      uncrossed(at, node, target).try { |miss| return miss }

      explained(miss(target, compounds[at].combinator), at, tried)
    end

    private def explained(miss : Selectors::Miss, at : Int32, tried : Array({Int32, Trees::Node})) : Selectors::Miss
      return miss if at == 0

      compound = compounds[at - 1]
      nodes = tried.compact_map { |index, node| node if index == at && !node.root? }
      nodes.uniq(&.object_id).each do |node|
        failure = compound.failure(node) || next
        miss.text("; ").value(node.label).text(": ")
        miss.segments.concat(failure.segments)
      end

      miss
    end

    private def unplaced(at : Int32, node : Trees::Node, target : String) : Selectors::Miss?
      return nil unless at == compounds.size - 1 && at > 0 && compounds[at].combinator.is_a?(Child)

      compound = compounds[at - 1]
      part = compound.pseudo_node || return nil
      owner = node.owner || return nil
      return nil unless compound.matches?(owner) && node.attribute.try(&.naming.same?(part.name))

      positions = part.simple_selectors.compact_map(&.as?(Selectors::PositionSelector))
      position = positions.find { |found| !found.matches?(node) }

      position.try(&.placed(Selectors::Miss.new.text("expected ").value(target).text(" to hold it"), node))
    end

    private def uncrossed(at : Int32, node : Trees::Node, target : String) : Selectors::Miss?
      return nil unless at == compounds.size - 1 && at > 0 && compounds[at].combinator.is_a?(Cross)

      compound = compounds[at - 1]
      part = compound.pseudo_node || return nil
      referrer = node.crossed_from(part.name).find { |found| compound.matches?(found) } || return nil
      listed = crossed_list(part, referrer, node)
      position = positions(part).find { |found| !found.matches?(node, listed) }
      position.try(&.placed(Selectors::Miss.new.text("expected ").value(target).text(" to point at it"), node, listed))
    end

    private def miss(target : String, combinator : Descendant) : Selectors::Miss
      Selectors::Miss.new.text("expected an ancestor to match ").value(target).text(" but none does")
    end

    private def miss(target : String, combinator : Child) : Selectors::Miss
      Selectors::Miss.new.text("expected its parent to match ").value(target).text(" but it doesn't")
    end

    private def miss(target : String, combinator : Sibling) : Selectors::Miss
      Selectors::Miss.new.text("expected an earlier sibling to match ").value(target).text(" but none does")
    end

    private def miss(target : String, combinator : Cross) : Selectors::Miss
      Selectors::Miss.new.text("expected ").value(target).text(" to point at it but it doesn't")
    end

    private def unmatched(
      index : Int32, node : Trees::Node,
      from : Trees::Node? = nil,
      tried : Array({Int32, Trees::Node})? = nil,
    ) : Int32?
      combinator = compounds[index].combinator
      return unmatched_root(node, combinator, from) if index == 0

      unmatched_before(index, node, combinator, from, tried)
    end

    private def unmatched_root(node : Trees::Node, combinator : Child, from : Trees::Node?) : Int32?
      owner = node.owner
      owner.same?(from) || (from.nil? && owner.try(&.root?)) ? nil : 0
    end

    private def unmatched_root(
      node : Trees::Node,
      combinator : Descendant | Cross | Sibling,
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
      tried : Array({Int32, Trees::Node})?,
    ) : Int32?
      compound = compounds[index - 1]
      unmatched = index
      below = node
      while owner = below.owner
        if compound.matches?(owner) && compound.holds?(below)
          unmatched = unmatched(index - 1, owner, from, tried)
          return nil unless unmatched
        else
          tried.try(&.<<({index, owner}))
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
      tried : Array({Int32, Trees::Node})?,
    ) : Int32?
      compound = compounds[index - 1]
      owner = node.owner
      unless owner && compound.matches?(owner) && compound.holds?(node)
        owner.try { |found| tried.try(&.<<({index, found})) }
        return index
      end

      unmatched(index - 1, owner, from, tried)
    end

    private def unmatched_before(
      index : Int32,
      node : Trees::Node,
      combinator : Cross,
      from : Trees::Node?,
      tried : Array({Int32, Trees::Node})?,
    ) : Int32?
      compound = compounds[index - 1]
      unmatched = index
      part = compound.pseudo_node || return unmatched
      node.crossed_from(part.name).each do |referrer|
        unless compound.matches?(referrer) && placed?(part, referrer, node)
          tried.try(&.<<({index, referrer}))
          next
        end

        unmatched = unmatched(index - 1, referrer, from, tried)
        return nil unless unmatched
      end

      unmatched
    end

    private def unmatched_before(
      index : Int32,
      node : Trees::Node,
      combinator : Sibling,
      from : Trees::Node?,
      tried : Array({Int32, Trees::Node})?,
    ) : Int32?
      compound = compounds[index - 1]
      unmatched = index
      node.siblings.each do |sibling|
        break if sibling.same?(node)
        unless compound.matches?(sibling)
          tried.try(&.<<({index, sibling}))
          next
        end

        unmatched = unmatched(index - 1, sibling, from, tried)
        return nil unless unmatched
      end

      unmatched
    end

    def placed?(part : PseudoNode, referrer : Trees::Node, node : Trees::Node) : Bool
      tested = part.simple_selectors.reject(Selectors::PositionSelector)
      return false unless tested.empty? || Compound.new(tested, part.position).matches?(node)

      positions = positions(part)
      return true if positions.empty?

      listed = crossed_list(part, referrer, node)
      positions.all?(&.matches?(node, listed))
    end

    private def positions(part : PseudoNode) : Array(Selectors::PositionSelector)
      part.simple_selectors.compact_map(&.as?(Selectors::PositionSelector))
    end

    private def crossed_list(part : PseudoNode, referrer : Trees::Node, node : Trees::Node) : Array(Trees::Node)
      listed = referrer.referenced(part.name)
      listed.empty? ? node.siblings : listed
    end

    ROOT = ":root"
  end
end
