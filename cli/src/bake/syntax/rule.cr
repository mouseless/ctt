module Bake::Syntax
  # `outer` is the order of the rule a nested one sits in, which it inherits.
  record Rule, selectors : Array(Selector), declarations : Array(Declaration), position : Position, reason : String?, order : OrderSpec?,
    outer : OrderSpec? = nil do
    def text : String
      selectors.map(&.text).join(", ")
    end

    # Where the rule ends: its selectors' last `::name`, if any.
    def pseudo_element : PseudoElement?
      selectors.first.compounds.last.pseudo_element
    end

    def matches?(member : Domain::Member) : Bool
      selectors.any?(&.matches?(member))
    end

    # Each selector of a list is its own path, so each one that misses says
    # why, with its index in the list. A rule that matches has no misses.
    def misses(member : Domain::Member) : Array({Int32, Filters::Miss})
      return [] of {Int32, Filters::Miss} if matches?(member)

      selectors.each_with_index.compact_map { |selector, index| selector.failure(member).try { |miss| {index, miss} } }.to_a
    end
  end
end
