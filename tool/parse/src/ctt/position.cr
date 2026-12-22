module Ctt
  module Locator
    abstract def position : Position
    abstract def within(steps : Array(Int32)) : Locator
  end

  record Position, file : String, line : Int32, column : Int32, locator : Locator? = nil do
    def located : Position
      locator.try(&.position) || self
    end

    def within(steps : Array(Int32)) : Position
      locator.try { |found| copy_with(locator: found.within(steps)) } || self
    end

    def to_s(io : IO) : Nil
      io << file << ':' << line << ':' << column
    end
  end
end
