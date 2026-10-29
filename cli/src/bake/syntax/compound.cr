module Bake::Syntax
  record Compound, element : String?, filters : Array(Filters::Filter), position : Position do
    def matches?(member : Domain::Member) : Bool
      filters.all?(&.matches?(member))
    end

    def failed_filter(member : Domain::Member) : Filters::Filter?
      filters.find { |filter| !filter.matches?(member) }
    end

    def to_s(io : IO) : Nil
      io << element if element
      filters.each(&.to_s(io))
    end
  end
end
