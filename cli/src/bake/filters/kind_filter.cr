require "./filter"

module Bake::Filters
  struct KindFilter < Filter
    ANY   = "member"
    KINDS = Domain::MemberKind.names.map(&.downcase).to_set << ANY

    def matches?(member : Domain::Member) : Bool
      name == ANY || member.kind.keyword == name
    end

    def failure(member : Domain::Member) : Miss
      Miss.new.text("expected kind to be ").value(to_s).text(" but it is ").value(":#{member.kind.keyword}")
    end

    def to_s(io : IO) : Nil
      io << ':' << name
    end
  end
end
