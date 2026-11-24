module Ctt::Syntax
  enum ValueKind
    Name
    Text
    Number
    Boolean
    Null
    Empty
    Call
    Block
    Entry
  end

  record Value,
    kind : ValueKind,
    text : String,
    position : Position,
    args : Array(Value) = [] of Value,
    selectors : Array(Selector) = [] of Selector,
    exact : Bool = false,
    from : Array(Value) = [] of Value do
    OF = "of"

    WORD_AUTO = "auto"
    WORD_NULL = "null"

    BOOLEANS = {"true" => true, "false" => false}

    def auto? : Bool
      kind.name? && !exact && text == WORD_AUTO
    end

    def null? : Bool
      kind.name? && !exact && text == WORD_NULL
    end

    def key : Value?
      key_at.try { |at| args[at] }
    end

    def key_at : Int32?
      return (args.empty? ? nil : 0) if kind.entry?

      args.index { |arg| arg.kind.text? || arg.kind.call? } if kind.block?
    end

    def type_name : Value?
      return args.last?.try { |last| last if last.kind.name? } if kind.entry?

      args.find(&.kind.name?) if kind.block? || kind.text?
    end

    def self.json(values : Array(Value)) : JSON::Any
      first = values.first
      return JSON::Any.new([] of JSON::Any) if first.kind.empty?
      if first.kind.entry?
        return JSON::Any.new(values.to_h { |entry| {entry.args.first.text, entry.args.last.to_json_any} })
      end
      return first.to_json_any if values.size == 1

      JSON::Any.new(values.map(&.to_json_any))
    end

    def to_json_any : JSON::Any
      case kind
      in .text?, .name?                            then JSON::Any.new(text)
      in .number?                                  then JSON::Any.new(text.includes?('.') ? text.to_f64 : text.to_i64)
      in .boolean?                                 then JSON::Any.new(BOOLEANS[text])
      in .null?, .block?, .empty?, .call?, .entry? then JSON::Any.new(nil)
      end
    end

    def to_s(io : IO) : Nil
      return io << text << '(' << selectors.join(", ", &.text) << ')' unless selectors.empty?
      unless from.empty?
        io << text << '(' << args.first << ' ' << OF << ' ' << from.first
        args.skip(1).each { |arg| io << ", " << arg }

        return io << ')'
      end
      return io << text << '(' << args.join(", ") << ')' if kind.call?
      return io << args.join(' ') if kind.entry?

      kind.text? ? text.inspect(io) : io << text
    end
  end
end
