require "./filter"

module Bake::Filters
  # The member's kind: the element in enrich targets (`type`), a pseudo-class
  # in compose ones (`:method`).
  struct KindFilter < Filter
    getter? pseudo : Bool

    def initialize(name : String, position : Position, @pseudo : Bool = false)
      super(name, position)
    end

    def matches?(member : Domain::Member) : Bool
      member.kind_id == id
    end

    def failure(member : Domain::Member) : Miss
      Miss.new.text("expected kind to be ").value(to_s).text(" but it is ").value(member.kind.keyword)
    end

    def to_s(io : IO) : Nil
      io << ':' if pseudo?
      io << name
    end
  end
end
