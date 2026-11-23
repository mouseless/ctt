require "./simple_selector"

module Ctt::Selectors
  struct ItemSelector < SimpleSelector
    def initialize(position : Position)
      super("", position)
    end

    def matches?(node : Domain::Node) : Bool
      node.item.nil? || node.blocks.includes?(position)
    end

    def failure(node : Domain::Node) : Miss
      Miss.new.text("expected the item the block at ").value("#{position.line}:#{position.column}").text(" adds")
    end

    def to_s(io : IO) : Nil
    end
  end
end
