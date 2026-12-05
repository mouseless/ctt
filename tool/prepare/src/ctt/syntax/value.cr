module Ctt::Syntax
  struct Value
    def self.json(values : Array(Value)) : JSON::Any
      first = values.first
      return JSON::Any.new([] of JSON::Any) if first.kind.empty?
      if first.kind.entry?
        return JSON::Any.new(values.to_h { |entry| {entry.args.first.text, entry.args.last.to_json_any} })
      end
      return first.to_json_any if values.size == 1

      JSON::Any.new(values.map(&.to_json_any))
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
      return args.find { |arg| arg.kind.name? && !arg.auto? } if kind.block?

      args.find(&.kind.name?) if kind.text?
    end

    def auto_block? : Bool
      kind.block? && args.any?(&.auto?)
    end
  end
end
