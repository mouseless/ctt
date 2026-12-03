module Ctt::Selectors
  struct PositionSelector
    def self.kept(simple_selectors : Array(SimpleSelector), size : Int32) : Array(Int32)
      positions = simple_selectors.compact_map(&.as?(PositionSelector))

      (0...size).select { |at| positions.all?(&.at?(at, size)) }
    end

    def matches?(node : Trees::Node, list : Array(Trees::Node) = node.siblings) : Bool
      place(node, list).try { |at, size| at?(at, size) } || false
    end

    def failure(node : Trees::Node) : Miss
      placed(Miss.new.text("expected ").value(to_s), node)
    end

    def placed(miss : Miss, node : Trees::Node, list : Array(Trees::Node) = node.siblings) : Miss
      counted = of.try(&.join(", ", &.text))
      at, size = place(node, list) || return miss.text(" but it doesn't match ").value(counted || "")

      miss.text(" but it is ").value("#{at + 1}").text(" of ").value("#{size}")
      counted.try { |text| miss.text(" ").value(text) }

      miss
    end

    private def place(node : Trees::Node, list : Array(Trees::Node) = node.siblings) : {Int32, Int32}?
      of.try do |selectors|
        return nil unless selectors.any?(&.matches?(node))

        list = list.select { |sibling| selectors.any?(&.matches?(sibling)) }
      end
      at = list.index(&.same?(node)) || return nil

      {at, list.size}
    end
  end
end
