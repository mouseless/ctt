require "./filter"

module Bake::Filters
  struct KindFilter < Filter
    ANY    = "member"
    ANY_ID = Domain::Names.id(ANY)

    def matches?(member : Domain::Member) : Bool
      id == ANY_ID || member.kind_id == id
    end

    def failure(member : Domain::Member) : Miss
      Miss.new.text("expected kind to be ").value(to_s).text(" but it is ").value(":#{member.kind.keyword}")
    end

    def to_s(io : IO) : Nil
      io << ':' << name
    end
  end
end
