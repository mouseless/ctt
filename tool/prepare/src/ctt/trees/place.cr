module Ctt::Trees
  record Place,
    holder : Hash(String, Value)? = nil,
    steps : Array(String | Int32) = [] of String | Int32,
    on_key : Bool = false do
    def self.at(holder : Hash(String, Value), *steps : String | Int32, on_key : Bool = false) : Place
      new(holder, steps.to_a.map(&.as(String | Int32)), on_key)
    end

    def within(index : Int32?) : Place
      index ? copy_with(steps: steps + [index.as(String | Int32)]) : self
    end

    def indices : Array(Int32)
      steps.compact_map(&.as?(Int32))
    end
  end
end
