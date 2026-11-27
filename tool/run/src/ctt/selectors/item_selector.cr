module Ctt::Selectors
  struct ItemSelector
    def matches?(node : Trees::Node) : Bool
      node.item.nil? || node.blocks.includes?(position)
    end

    def failure(node : Trees::Node) : Miss
      Miss.new.text("expected the item the block at ").value("#{position.line}:#{position.column}").text(" adds")
    end
  end
end
