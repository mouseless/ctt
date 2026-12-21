module Ctt::Syntax
  enum ValueKind
    Name
    Text
    Number
    Boolean
    None
    Empty
    Call
    Block
    Entry
    Json
  end

  record Value,
    kind : ValueKind,
    text : String,
    position : Position,
    args : Array(Value) = [] of Value,
    selectors : Array(Selector) = [] of Selector,
    exact : Bool = false,
    from : Array(Value) = [] of Value,
    default : Position? = nil do
    OF = "of"

    WORD_AUTO  = "auto"
    WORD_JSON  = "json"
    JSON_SHOWN = "JSON"
    WORD_NONE  = "none"
    WORD_EMPTY = "empty"

    BOOLEANS = {"true" => true, "false" => false}

    def type_name : Value?
      return args.last?.try { |last| last if last.kind.name? } if kind.entry?
      return args.find { |arg| arg.kind.name? && !arg.auto? } if kind.block?

      args.find(&.kind.name?) if kind.text?
    end

    def auto? : Bool
      kind.name? && !exact && text == WORD_AUTO
    end

    def self.number(text : String) : Trees::Value
      Trees::Value.new(text.includes?('.') ? text.to_f64 : text.to_i64)
    end

    def to_value : Trees::Value
      case kind
      in .text?, .name?                            then Trees::Value.new(text)
      in .number?                                  then Value.number(text)
      in .boolean?                                 then Trees::Value.new(BOOLEANS[text])
      in .json?                                    then json_value
      in .none?, .block?, .empty?, .call?, .entry? then Trees::NONE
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
      return io << WORD_JSON << '(' << (args.first? || text) << ')' if kind.json?
      return io << args.join(' ') if kind.entry?
      return io << args.join(' ') << ' ' << text if kind.name? && !args.empty?

      kind.text? ? text.inspect(io) : io << text
    end

    private def json_value : Trees::Value
      return Trees::NONE unless args.empty?

      JSON.parse(text).to_json_value
    end
  end
end
