module Bake::Syntax
  enum ValueKind
    Name
    Text
    Number
    Boolean
    Null
    # `empty`: the attribute type's empty value, which the compiler gives.
    Empty
    # `exclude("Sale")`: a function, `text` its name, with its `args`;
    # `select(...)` takes `selectors` instead.
    Call
    # `{ ... }`: a child node, its declarations the declaration's block.
    Block
  end

  # A declaration's value as written: a name (`entity`) or a literal.
  record Value, kind : ValueKind, text : String, position : Position, args : Array(Value) = [] of Value,
    selectors : Array(Selector) = [] of Selector do
    def literal? : Bool
      !kind.name?
    end

    # The literal as JSON, the way the tree holds it.
    def to_json_any : JSON::Any
      case kind
      in .text?, .name?                   then JSON::Any.new(text)
      in .number?                         then text.includes?('.') ? JSON::Any.new(text.to_f64) : JSON::Any.new(text.to_i64)
      in .boolean?                        then JSON::Any.new(text == "true")
      in .null?, .block?, .empty?, .call? then JSON::Any.new(nil)
      end
    end

    # As a sheet writes it: `"orders"`, `2`, `false`.
    def to_s(io : IO) : Nil
      return io << text << '(' << selectors.join(", ", &.text) << ')' unless selectors.empty?
      return io << text << '(' << args.join(", ") << ')' if kind.call?

      kind.text? ? text.inspect(io) : io << text
    end
  end
end
