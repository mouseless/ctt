module Ctt::Selectors
  abstract struct SimpleSelector
    getter name : String
    getter position : Position
    getter id : Int32

    def initialize(@name : String, @position : Position)
      @id = name.naming.id
    end

    abstract def to_s(io : IO) : Nil

    def computed? : Bool
      false
    end
  end
end
