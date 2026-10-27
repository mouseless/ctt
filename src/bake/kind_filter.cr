require "./filter"

module Bake
  struct KindFilter < Filter
    ANY   = "member"
    KINDS = MemberKind.names.map(&.downcase).to_set << ANY

    def matches?(member : Member) : Bool
      name == ANY || member.kind.keyword == name
    end

    def failure(member : Member) : String
      "kind is #{member.kind.keyword}"
    end

    def to_s(io : IO) : Nil
      io << ':' << name
    end
  end
end
