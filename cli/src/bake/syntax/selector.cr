module Bake::Syntax
  record Selector, compounds : Array(Compound), text : String do
    # The same selector, ending at a pseudo-element: what `&::name` nests.
    def ending_at(part : PseudoElement) : Selector
      compounds = self.compounds.dup
      compounds[-1] = compounds[-1].copy_with(pseudo_element: part)

      copy_with(compounds: compounds, text: "#{text}::#{part.name}")
    end

    # Right to left: the node itself first, its owners only on a hit.
    def matches?(node : Domain::Node) : Bool
      compounds.last.matches?(node) && unmatched_owner(compounds.size - 2, node.owner).nil?
    end

    def failure(node : Domain::Node) : Filters::Miss?
      if filter = compounds.last.failed_filter(node)
        return filter.failure(node)
      end

      unmatched = unmatched_owner(compounds.size - 2, node.owner)

      unmatched && Filters::Miss.new.text("expected an owner to match ").value(unmatched.to_s).text(" but none does")
    end

    private def unmatched_owner(index : Int32, candidate : Domain::Node?) : Compound?
      return nil if index < 0

      compound = compounds[index]
      while current = candidate
        return unmatched_owner(index - 1, current.owner) if compound.matches?(current)

        candidate = current.owner
      end

      compound
    end
  end
end
