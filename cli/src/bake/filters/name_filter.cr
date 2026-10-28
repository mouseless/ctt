require "./filter"

module Bake::Filters
  struct NameFilter < Filter
    def matches?(member : Domain::Member) : Bool
      Domain::Naming.matches?(name, member.name)
    end

    def failure(member : Domain::Member) : Miss
      Miss.new.text("expected name to be ").value(to_s).text(" but it is ").value("##{Domain::Naming.kebab(member.name)}")
    end

    def to_s(io : IO) : Nil
      io << '#' << name
    end
  end
end
