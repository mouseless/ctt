require "./filter"

module Bake::Filters
  # `[base.entity]`, `[method#update]`, `[property-type[is-enum]]`: the member
  # a field references, or the nearest owner of that kind, filtered like a
  # member, brackets included.
  struct ReferenceFilter < Filter
    getter filters : Array(Filter)

    def initialize(name : String, position : Position, @filters : Array(Filter))
      super(name, position)
    end

    def matches?(member : Domain::Member) : Bool
      target = member.related(name)

      !target.nil? && filters.all?(&.matches?(target))
    end

    def failure(member : Domain::Member) : Miss
      miss = Miss.new.text("expected ").value(to_s)
      target = member.related(name)
      return miss.text(" but it has no #{name}") unless target

      miss.text(" but its #{name} is ").value(target.label)
    end

    def to_s(io : IO) : Nil
      io << '[' << name
      filters.each(&.to_s(io))
      io << ']'
    end
  end
end
