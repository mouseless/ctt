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

      first.filters.empty? && !first.child && !first.pseudo_element.nil?
    end

    # The node this selector's node holds in `attribute`: `x::attribute > *`,
    # in a list only the item the block at `block` adds.
    def holding(attribute : String, block : Position) : Selector
      last = compounds.last.copy_with(pseudo_element: PseudoElement.new(attribute, compounds.last.position))
      held = Compound.new([Filters::ItemFilter.new(block)] of Filters::Filter, last.position, child: true)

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
      placed[0] = placed[0].copy_with(child: at.child)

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

    # The compounds before `index` against the owners of `node`, which
    # matched the compound at `index`: a `>` tries its owner alone, and `::x`
    # only the owner holding it, or the node above it, in `x`. A hit whose own
    # owners miss tries the next one up, so `a > b c` finds the `b` right
    # under an `a`; a `>` opening the selector steps from the root. What
    # missed last, if nothing matched, and whether a `>` tried the owner
    # alone.
    private def unmatched_owner(index : Int32, node : Domain::Node) : {String, Bool}?
      return node.owner && {ROOT, true} if index == 0 && compounds[0].child
      return nil if index == 0

      compound = compounds[index - 1]
      unmatched = {compound.to_s, compounds[index].child}
      below = node
      while owner = below.owner
        if compound.matches?(owner) && holds?(compound, below)
          unmatched = unmatched_owner(index - 1, owner)
          return nil unless unmatched
        end
        break if compounds[index].child

        below = owner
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
