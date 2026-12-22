module Ctt::Trees
  struct Value
    def as_items : Array(Item)
      return [] of Item if none?
      return [Entry.new(self).as(Item)] if json?

      as_h?.try { |hash| return hash.map { |key, value| Entry.new(value, key).as(Item) } }
      as_a?.try { |list| return list.map { |value| Entry.new(value).as(Item) } }

      [Entry.new(self).as(Item)]
    end

    def json_any : JSON::Any
      case held = raw
      in None                         then JSON::Any.new(nil)
      in Json                         then held.value
      in Bool, Int64, Float64, String then JSON::Any.new(held)
      in Array(Value)                 then JSON::Any.new(held.map(&.json_any))
      in Hash(String, Value)          then JSON::Any.new(held.transform_values(&.json_any))
      end
    end
  end
end
