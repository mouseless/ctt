module Bake::Syntax
  enum ValueKind
    Name
    Text
    Number
    Boolean
    Null
    # `empty`: the attribute type's empty value, which the compiler gives.
    Empty
    # `{ ... }`: a child node, its declarations the declaration's block.
    Block
  end

  # A declaration's value as written: a name (`entity`) or a literal.
  record Value, kind : ValueKind, text : String, position : Position do
    def literal? : Bool
      !kind.name?
    end

    # The literal as JSON, the way the tree holds it.
    def to_json_any : JSON::Any
      case kind
      in .text?, .name?           then JSON::Any.new(text)
      in .number?                 then text.includes?('.') ? JSON::Any.new(text.to_f64) : JSON::Any.new(text.to_i64)
      in .boolean?                then JSON::Any.new(text == "true")
      in .null?, .block?, .empty? then JSON::Any.new(nil)
      end
    end

    # As a sheet writes it: `"orders"`, `2`, `false`.
    def to_s(io : IO) : Nil
      kind.text? ? text.inspect(io) : io << text
    end
  end
end
