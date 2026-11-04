module Bake::Syntax
  # `::name` at a compound's end; the target says what it is: in
  # `annotations`, the annotation a rule edits.
  record PseudoElement, name : String, position : Position, filters : Array(Filters::FieldFilter) = [] of Filters::FieldFilter do
    # Whether one instance passes the filters inside the parentheses.
    def picks?(properties : Hash(String, JSON::Any)) : Bool
      filters.all?(&.matches?(properties))
    end
  end

  record Compound, filters : Array(Filters::Filter), position : Position, pseudo_element : PseudoElement? = nil do
    def matches?(member : Domain::Member) : Bool
      filters.all?(&.matches?(member))
    end

    def failed_filter(member : Domain::Member) : Filters::Filter?
      filters.find { |filter| !filter.matches?(member) }
    end

    def to_s(io : IO) : Nil
      io << '*' if filters.empty?
      filters.each(&.to_s(io))
      pseudo_element.try { |part| io << "::" << part.name }
    end
  end
end
