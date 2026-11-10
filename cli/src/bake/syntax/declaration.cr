module Bake::Syntax
  # `property: value;`: one value, or several separated by commas for a
  # list, `aliases: "Sale", "Purchase";`; a child node's `{ ... }` holds its
  # declarations in `block`.
  record Declaration, property : String, values : Array(Value), position : Position, order : OrderSpec?,
    block : Array(Declaration) do
    # The first value, the only one but in a list.
    def value : Value
      values.first
    end
  end
end
