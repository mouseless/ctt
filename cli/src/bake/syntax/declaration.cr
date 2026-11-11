module Bake::Syntax
  # `property: value;`: one value, or several separated by commas for a
  # list, `aliases: "Sale", "Purchase";`; a child node's `{ ... }` builds
  # it, its declarations a rule of their own.
  record Declaration, property : String, values : Array(Value), position : Position, order : OrderSpec? do
    # The first value, the only one but in a list.
    def value : Value
      values.first
    end
  end
end
