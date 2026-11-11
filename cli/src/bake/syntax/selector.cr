module Bake::Syntax
  record Selector, compounds : Array(Compound), text : String do
    # What a selector opening with `>` steps from, outside a nested rule.
    ROOT = ":root"

    # This selector nested in a rule selecting with `parent`: the parent's
    # selector where `&` stands; opening on `::x`, the parent's node's own
    # attribute; else a node under the parent's.
    def nested_in(parent : Selector) : Selector
      if index = compounds.index(&.ampersand)
        placed = parent.placed_at(compounds[index])

        return Selector.new(compounds[0...index] + placed + compounds[index + 1..], text.sub('&', parent.text))
      end
      return Selector.new(parent.compounds + compounds, "#{parent.text} #{text}") unless opens_on_attribute?

      held = parent.compounds.last.copy_with(pseudo_element: compounds.first.pseudo_element)

      Selector.new(parent.compounds[0...-1] + [held] + compounds[1..], "#{parent.text}#{text}")
    end

    # `::x > ...`: opening on a node's own attribute, with no element or
    # filter before it.
    private def opens_on_attribute? : Bool
      first = compounds.first

      first.filters.empty? && first.combinator.is_a?(Descendant) && !first.pseudo_element.nil?
    end

    # The node this selector's node holds in `attribute`: `x::attribute > *`,
    # in a list only the item the block at `block` adds.
    def holding(attribute : String, block : Position) : Selector
      last = compounds.last.copy_with(pseudo_element: PseudoElement.new(attribute, compounds.last.position))
      held = Compound.new([Filters::ItemFilter.new(block)] of Filters::Filter, last.position, combinator: Child.new)

      Selector.new(compounds[0...-1] + [last, held], "#{text}::#{attribute} > *")
    end

    # This selector's compounds standing for `&` in `at`: its last one takes
    # `at`'s filters, a kind before `&` first, and its first one `at`'s
    # combinator.
    protected def placed_at(at : Compound) : Array(Compound)
      kinds, rest = at.filters.partition { |filter| filter.is_a?(Filters::KindFilter) && !filter.pseudo? }
      last = compounds.last
      merged = last.copy_with(
        filters: kinds + last.filters + rest,
        pseudo_element: at.pseudo_element || last.pseudo_element,
      )
      placed = compounds[0...-1] + [merged]
      placed[0] = placed[0].copy_with(combinator: at.combinator)

      placed
    end

    # Right to left: the node itself first, its owners only on a hit.
    def matches?(node : Domain::Node) : Bool
      compounds.last.matches?(node) && unmatched_owner(compounds.size - 1, node).nil?
    end

    def failure(node : Domain::Node) : Filters::Miss?
      if filter = compounds.last.failed_filter(node)
        return filter.failure(node)
      end

      target, direct = unmatched_owner(compounds.size - 1, node) || return nil
      return Filters::Miss.new.text("expected its owner to match ").value(target).text(" but it doesn't") if direct

      Filters::Miss.new.text("expected an owner to match ").value(target).text(" but none does")
    end

    # The compounds before `index` against the nodes `node`, which matched
    # the compound at `index`, joins by its combinator; `::x` takes only the
    # node holding it in `x`, or pointing at it through `x`. What missed
    # last, if nothing matched, and whether one node alone was tried.
    private def unmatched_owner(index : Int32, node : Domain::Node) : {String, Bool}?
      combinator = compounds[index].combinator
      return unmatched_root(node, combinator) if index == 0

      unmatched_before(index, node, combinator)
    end

    # Opening the selector, `>` steps from the root.
    private def unmatched_root(node : Domain::Node, combinator : Child) : {String, Bool}?
      node.owner && {ROOT, true}
    end

    private def unmatched_root(node : Domain::Node, combinator : Descendant | Cross) : {String, Bool}?
      nil
    end

    # A space: any owner above, nearest first; a hit whose own owners miss
    # tries the next one up, so `a > b c` finds the `b` right under an `a`.
    private def unmatched_before(index : Int32, node : Domain::Node, combinator : Descendant) : {String, Bool}?
      compound = compounds[index - 1]
      unmatched = {compound.to_s, false}
      below = node
      while owner = below.owner
        if compound.matches?(owner) && holds?(compound, below)
          unmatched = unmatched_owner(index - 1, owner)
          return nil unless unmatched
        end

        below = owner
      end

      unmatched
    end

    # `>`: the owner alone.
    private def unmatched_before(index : Int32, node : Domain::Node, combinator : Child) : {String, Bool}?
      compound = compounds[index - 1]
      owner = node.owner
      return {compound.to_s, true} unless owner && compound.matches?(owner) && holds?(compound, node)

      unmatched_owner(index - 1, owner)
    end

    # `x::ref -> node`: the nodes whose ref, the compound's `::ref`, points
    # at `node`.
    private def unmatched_before(index : Int32, node : Domain::Node, combinator : Cross) : {String, Bool}?
      compound = compounds[index - 1]
      unmatched = {compound.to_s, true}
      part = compound.pseudo_element || return unmatched
      node.referring(part.name).each do |referrer|
        next unless compound.matches?(referrer)

        unmatched = unmatched_owner(index - 1, referrer)
        return nil unless unmatched
      end

      unmatched
    end

    # Whether `node` is in the attribute a compound's `::x` names, if any.
    private def holds?(compound : Compound, node : Domain::Node) : Bool
      part = compound.pseudo_element || return true

      node.attribute.try { |attribute| Domain::Names.id(attribute) == Domain::Names.id(part.name) } || false
    end
  end
end
