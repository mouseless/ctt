module Bake
  record Position, file : String, line : Int32, column : Int32 do
    def to_s(io : IO) : Nil
      io << file << ':' << line << ':' << column
    end
  end
end
