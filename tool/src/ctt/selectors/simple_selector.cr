module Ctt::Selectors
  abstract struct SimpleSelector
    getter name : String
    getter position : Position
    getter id : Int32

    def initialize(@name : String, @position : Position)
      @id = name.naming.id
    end

    abstract def matches?(node : Trees::Node) : Bool
    abstract def failure(node : Trees::Node) : Miss
    abstract def to_s(io : IO) : Nil
  end
end
