module Bake::Selectors
  abstract struct SimpleSelector
    getter name : String
    getter position : Position
    getter id : Int32

    def initialize(@name : String, @position : Position)
      @id = Domain::Names.id(name)
    end

    abstract def matches?(node : Domain::Node) : Bool
    abstract def failure(node : Domain::Node) : Miss
    abstract def to_s(io : IO) : Nil
  end
end
