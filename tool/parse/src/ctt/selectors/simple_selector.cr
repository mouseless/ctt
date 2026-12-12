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

    def node_type_name : String?
    end

    def source_type_name : String?
    end

    def source? : Bool
      false
    end

    def pasted_type_name : String?
      node_type_name
    end
  end
end
