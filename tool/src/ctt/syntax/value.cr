module Ctt::Syntax
  enum ValueKind
    Name
    Text
    Number
    Boolean
    Null
    # `empty`: the attribute type's empty value, which the compiler gives.
    Empty
    # `remove("Sale")`: a function, `text` its name, with its `args`;
    # `select(...)` takes `selectors` instead.
    Call
    # `{ ... }`: a child node, its declarations the declaration's block; its
    # key, `"new" { ... }`, and its node type's name, `tag { ... }`, its
    # args. A key with a type and no block, `"new" tag`, is text, its type
    # its arg.
    Block
    # `"page title" "Order"`: a hash's entry, its key and its value its args.
    Entry
  end

  # A declaration's value as written: a name (`entity`) or a literal.
  record Value, kind : ValueKind, text : String, position : Position, args : Array(Value) = [] of Value,
    selectors : Array(Selector) = [] of Selector do
    BOOLEANS = {"true" => true, "false" => false}

    # `auto`: its attribute's default, or the node it builds.
    def auto? : Bool
      kind.name? && text == Transforming::ValueChecker::AUTO
    end

    # A block's or an entry's key, the ID its node takes: text, or a call
    # giving it.
    def key : Value?
      return args.first? if kind.entry?

      args.find { |arg| arg.kind.text? || arg.kind.call? } if kind.block?
    end

    # The node type's name a block or a key gives, `tag { ... }`, or after a
    # call's key, `attr(label) tag`.
    def type_name : Value?
      return args.last?.try { |last| last if last.kind.name? } if kind.entry?

      args.find(&.kind.name?) if kind.block? || kind.text?
    end

    def to_json_any : JSON::Any
      case kind
      in .text?, .name?                            then JSON::Any.new(text)
      in .number?                                  then JSON::Any.new(text.includes?('.') ? text.to_f64 : text.to_i64)
      in .boolean?                                 then JSON::Any.new(BOOLEANS[text])
      in .null?, .block?, .empty?, .call?, .entry? then JSON::Any.new(nil)
      end
    end

    # As a sheet writes it: `"orders"`, `2`, `false`.
    def to_s(io : IO) : Nil
      return io << text << '(' << selectors.join(", ", &.text) << ')' unless selectors.empty?
      return io << text << '(' << args.join(", ") << ')' if kind.call?
      return io << args.join(' ') if kind.entry?

      kind.text? ? text.inspect(io) : io << text
    end
  end
end
