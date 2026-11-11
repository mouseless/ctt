module Bake::Filters
  abstract struct Filter
    getter name : String
    getter position : Position
    getter id : Int32

    def initialize(@name : String, @position : Position)
      @id = Domain::Names.id(name)
    end

    abstract def matches?(node : Domain::Node) : Bool
    abstract def failure(node : Domain::Node) : Miss
    abstract def to_s(io : IO) : Nil

    # As written after a dot in brackets, `[a.b="x"]`: without its own
    # brackets, where it has any.
    def to_s_dotted(io : IO) : Nil
      to_s(io)
    end
  end
end
