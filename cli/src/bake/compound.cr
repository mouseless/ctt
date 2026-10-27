module Bake
  record Compound, element : String?, filters : Array(Filter) do
    def matches?(member : Member) : Bool
      filters.all?(&.matches?(member))
    end

    def failed_filter(member : Member) : Filter?
      filters.find { |filter| !filter.matches?(member) }
    end

    def to_s(io : IO) : Nil
      io << element if element
      filters.each(&.to_s(io))
    end
  end
end
