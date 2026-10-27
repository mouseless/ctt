require "./filter"

module Bake
  struct NameFilter < Filter
    def matches?(member : Member) : Bool
      Naming.matches?(name, member.name)
    end

    def failure(member : Member) : String
      "name is #{member.name}"
    end

    def to_s(io : IO) : Nil
      io << '#' << name
    end
  end
end
