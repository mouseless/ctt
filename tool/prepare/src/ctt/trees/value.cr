module Ctt::Trees
  struct Value
    def as_items : Array(Item)
      return [] of Item if none?
      return [Entry.new(self).as(Item)] if json?

      as_h?.try { |hash| return hash.map { |key, value| Entry.new(value, key).as(Item) } }
      as_a?.try { |list| return list.map { |value| Entry.new(value).as(Item) } }

      [Entry.new(self).as(Item)]
    end
  end
end
