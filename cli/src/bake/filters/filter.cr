module Bake::Filters
  abstract struct Filter
    getter name : String
    getter position : Position

    def initialize(@name : String, @position : Position)
    end

    abstract def matches?(member : Domain::Member) : Bool
    abstract def failure(member : Domain::Member) : Miss
    abstract def to_s(io : IO) : Nil
  end
end
