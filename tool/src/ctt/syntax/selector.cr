module Ctt::Syntax
  record Selector, compounds : Array(Compound), text : String do
    # What a selector opening with `>` steps from, outside a nested rule.
    ROOT = ":root"

    # This selector nested in a rule selecting with `parent`: the parent's
    # selector where `&` stands; opening on `::x`, the parent's node's own
    # attribute; else a node under the parent's.
    def nested_in(parent : Selector) : Selector
      if index = compounds.index(&.ampersand)
        placed = parent.placed_at(compounds[index])

        return Selector.new(compounds[0...index] + placed + compounds[index + 1..], written_at(index, parent))
      end
      return Selector.new(parent.compounds + compounds, "#{parent.text} #{text}") unless opens_on_attribute?

      held = parent.compounds.last.copy_with(pseudo_node: compounds.first.pseudo_node)

      Selector.new(parent.compounds[0...-1] + [held] + compounds[1..], "#{parent.text}#{text}")
    end

    # The text with the parent's where `&` stands; a type before `&` takes
    # its last compound's place, `child&` under `parent > *` being
    # `parent > child`.
    private def written_at(index : Int32, parent : Selector) : String
      at = text.index('&').not_nil!
      typed = compounds[index].simple_selectors.select do |simple_selector|
        simple_selector.is_a?(Selectors::TypeSelector) && !simple_selector.pseudo?
      end.join(&.to_s)
      before = text[0...at]
      last = parent.compounds.last.to_s
      unless !typed.empty? && before.ends_with?(typed) && parent.text.ends_with?(last)
        return text.sub('&', parent.text)
      end

      own = last == "*" ? "" : last
      "#{before.rchop(typed)}#{parent.text.rchop(last)}#{typed}#{own}#{text[at + 1..]}"
    end

    # `::x > ...`
    private def opens_on_attribute? : Bool
      first = compounds.first

      first.simple_selectors.empty? && first.combinator.is_a?(Descendant) && !first.pseudo_node.nil?
    end

    # The node this selector's node holds in `attribute`: `x::attribute > *`,
    # in a list only the item the block at `block` adds.
    def holding(attribute : String, block : Position) : Selector
      last = compounds.last.copy_with(pseudo_node: PseudoNode.new(attribute, compounds.last.position))
      held = Compound.new(
        [Selectors::ItemSelector.new(block)] of Selectors::SimpleSelector,
        last.position,
        combinator: Child.new,
      )

      Selector.new(compounds[0...-1] + [last, held], "#{text}::#{attribute} > *")
    end

    # This selector's compounds standing for `&` in `at`.
    protected def placed_at(at : Compound) : Array(Compound)
      types, rest = at.simple_selectors.partition do |simple_selector|
        simple_selector.is_a?(Selectors::TypeSelector) && !simple_selector.pseudo?
      end

      last = compounds.last
      merged = last.copy_with(
        simple_selectors: types + last.simple_selectors + rest,
        pseudo_node: at.pseudo_node || last.pseudo_node,
      )
      placed = compounds[0...-1] + [merged]
      placed[0] = placed[0].copy_with(combinator: at.combinator)

      placed
    end

    # Right to left: the node itself first, its owners only on a hit.
    # From `from`, where a `>` opening it steps from: a rule's node, for a
    # selector inside `select()`; `:root` when nil.
    def matches?(node : Domain::Node, from : Domain::Node? = nil) : Bool
      compounds.last.matches?(node) && unmatched(compounds.size - 1, node, from).nil?
    end

    def failure(node : Domain::Node) : Selectors::Miss?
      if simple_selector = compounds.last.failed_simple_selector(node)
        return simple_selector.failure(node)
      end

      at = unmatched(compounds.size - 1, node) || return nil
      target = at == 0 ? ROOT : compounds[at - 1].to_s

      miss(target, compounds[at].combinator)
    end

    # What a combinator expected of the compound `target` before it.
    private def miss(target : String, combinator : Descendant) : Selectors::Miss
      Selectors::Miss.new.text("expected an ancestor to match ").value(target).text(" but none does")
    end

    private def miss(target : String, combinator : Child) : Selectors::Miss
      Selectors::Miss.new.text("expected its parent to match ").value(target).text(" but it doesn't")
    end

    private def miss(target : String, combinator : Cross) : Selectors::Miss
      Selectors::Miss.new.text("expected ").value(target).text(" to point at it but it doesn't")
    end

    # The compounds before `index` against the nodes `node`, which matched
    # the compound at `index`, joins by its combinator. If nothing matched,
    # the index of the compound whose combinator tried last: what missed is
    # the compound before it, or the root at 0. Matching runs it per
    # candidate, so it builds no text.
    private def unmatched(index : Int32, node : Domain::Node, from : Domain::Node? = nil) : Int32?
      combinator = compounds[index].combinator
      return unmatched_root(node, combinator, from) if index == 0

      unmatched_before(index, node, combinator, from)
    end

    # Opening the selector, `>` steps from `from`, or from the root.
    private def unmatched_root(node : Domain::Node, combinator : Child, from : Domain::Node?) : Int32?
      node.owner.same?(from) ? nil : 0
    end

    private def unmatched_root(
      node : Domain::Node,
      combinator : Descendant | Cross,
      from : Domain::Node?,
    ) : Int32?
      nil
    end

    # A space: any owner above, nearest first; a hit whose own owners miss
    # tries the next one up, so `a > b c` finds the `b` right under an `a`.
    private def unmatched_before(
      index : Int32,
      node : Domain::Node,
      combinator : Descendant,
      from : Domain::Node?,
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

    # `>`: the owner alone.
    private def unmatched_before(
      index : Int32,
      node : Domain::Node,
      combinator : Child,
      from : Domain::Node?,
    ) : Int32?
      compound = compounds[index - 1]
      owner = node.owner
      return index unless owner && compound.matches?(owner) && holds?(compound, node)

      unmatched(index - 1, owner, from)
    end

    # `x::ref -> node`: the nodes whose ref, the compound's `::ref`, points
    # at `node`, or whose parent it is, `::ref` naming its node type.
    private def unmatched_before(
      index : Int32,
      node : Domain::Node,
      combinator : Cross,
      from : Domain::Node?,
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

    # Whether `node` is in the attribute a compound's `::x` names, if any.
    private def holds?(compound : Compound, node : Domain::Node) : Bool
      part = compound.pseudo_node || return true

      node.attribute.try { |attribute| Domain::Naming.same?(attribute, part.name) } || false
    end
  end
end
