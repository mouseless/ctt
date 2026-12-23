module Ctt::Selectors
  class HasSelector
    @@frozen : Hash({Position, UInt64}, Bool)?
    @@index : Transforming::NodeIndex?

    def self.frozen(index : Transforming::NodeIndex, & : -> T) : T forall T
      @@frozen = {} of {Position, UInt64} => Bool
      @@index = index
      yield
    ensure
      @@frozen = nil
      @@index = nil
    end

    def matches?(node : Trees::Node) : Bool
      frozen = @@frozen
      return reaches?(node) unless frozen && stable?

      frozen.put_if_absent({position, node.object_id}) { reaches?(node) }
    end

    private def reaches?(node : Trees::Node) : Bool
      selectors.any? { |selector| reached?(selector, node) }
    end

    private def stable? : Bool
      sourced? && !computed? && selectors.none?(&.compounds.any?(&.scope?))
    end

    def failure(node : Trees::Node) : Miss
      miss = Miss.new.text("expected ").value(to_s)
      counted(miss, node) || miss.text(" but nothing under it matches")
    end

    private def reached?(selector : Syntax::Selector, node : Trees::Node) : Bool
      part = own_part(selector) || return reached(selector, node).any? || entry?(selector, node)
      return related?(node, part) unless values?(node, part)

      values = values(node, part) || return false
      PositionSelector.kept(part.simple_selectors, values.size).any?
    end

    private def reached(selector : Syntax::Selector, node : Trees::Node) : Array(Trees::Node)
      found = Search.new(sourced? ? @@index : nil).from(selector, node)
      first = selector.compounds.first
      return found unless first.root? || first.scope?

      found.select { |reached| below?(reached, node) }
    end

    private def entry?(selector : Syntax::Selector, node : Trees::Node) : Bool
      ending = Functions::Ending.new(selector)
      return false unless ending.entries?

      owner = ending.owner
      first = owner.compounds.first?
      owners = first && (owner.compounds.size > 1 || !first.simple_selectors.empty?) ? reached(owner, node) : node.alone
      owners.any? do |found|
        ending.each_entry(found) { return true }
        false
      end
    end

    private def below?(reached : Trees::Node, node : Trees::Node) : Bool
      owner = reached.owner
      while owner
        return true if owner.same?(node)

        owner = owner.owner
      end

      false
    end

    private def counted(miss : Miss, node : Trees::Node) : Miss?
      part = selectors.size == 1 ? own_part(selectors.first) : nil
      return nil unless part && values?(node, part)

      size = values(node, part).try(&.size) || return miss.text(" but it has no #{part.name}")
      miss.text(" but #{part.name} holds ").value("#{size}").text(" #{"value".wording.inflected(size)}")
    end

    private def own_part(selector : Syntax::Selector) : Syntax::PseudoNode?
      last = selector.compounds.last
      last.pseudo_node if selector.compounds.size == 1 && last.simple_selectors.empty?
    end

    private def values?(node : Trees::Node, part : Syntax::PseudoNode) : Bool
      node.node_type.attribute_named(part.name).try(&.holds_values?) || false
    end

    private def values(node : Trees::Node, part : Syntax::PseudoNode) : Array(Trees::Value)?
      given = node.attribute_value(part.name) || return nil

      given.items || [given]
    end

    private def related?(node : Trees::Node, part : Syntax::PseudoNode) : Bool
      related = node.related(part.name)
      related.any? { |found| holds?(part, found, related) }
    end

    private def holds?(part : Syntax::PseudoNode, node : Trees::Node, list : Array(Trees::Node)) : Bool
      positions, rest = part.simple_selectors.partition(PositionSelector)

      Syntax::Compound.new(rest, part.position).matches?(node) && positions.all?(&.matches?(node, list))
    end
  end
end
