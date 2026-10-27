module Bake
  record Selector, compounds : Array(Compound), text : String do
    def matches?(member : Member) : Bool
      failure(member).nil?
    end

    def failure(member : Member) : String?
      if filter = compounds.last.failed_filter(member)
        return "#{filter} -- #{filter.failure(member)}"
      end
      unmatched = unmatched_owner(compounds.size - 2, member.owner)

      unmatched ? "#{unmatched} -- no owner matches" : nil
    end

    private def unmatched_owner(index : Int32, candidate : Member?) : Compound?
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
