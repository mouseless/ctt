module Bake
  abstract struct Filter
    getter name : String
    getter position : Position

    def initialize(@name : String, @position : Position)
    end

    abstract def matches?(member : Member) : Bool
    abstract def failure(member : Member) : String
    abstract def to_s(io : IO) : Nil
  end
end
