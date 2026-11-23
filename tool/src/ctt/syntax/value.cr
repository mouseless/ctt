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

  record Value, kind : ValueKind, text : String, position : Position, args : Array(Value) = [] of Value,
    selectors : Array(Selector) = [] of Selector, exact : Bool = false, from : Array(Value) = [] of Value do
    OF = "of"

    BOOLEANS = {"true" => true, "false" => false}

    def auto? : Bool
      kind.name? && !exact && text == Transforming::ValueChecker::AUTO
    end

    def key : Value?
      return args.first? if kind.entry?

      args.find { |arg| arg.kind.text? || arg.kind.call? } if kind.block?
    end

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
