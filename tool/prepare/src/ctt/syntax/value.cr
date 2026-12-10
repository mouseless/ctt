module Ctt::Syntax
  struct Value
    def self.combined(values : Array(Value)) : Trees::Value
      first = values.first
      return Trees::Value.new([] of Trees::Value) if first.kind.empty?
      if first.kind.entry?
        return Trees::Value.new(values.to_h { |entry| {entry.args.first.text, entry.args.last.to_value} })
      end
      return first.to_value if values.size == 1

      Trees::Value.new(values.map(&.to_value))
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

    def named_type : Value?
      type_name || (self if kind.name? && !auto?)
    end

    def auto_block? : Bool
      kind.block? && args.any?(&.auto?)
    end
  end
end
