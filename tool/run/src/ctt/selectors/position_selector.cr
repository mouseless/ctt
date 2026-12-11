module Ctt::Selectors
  struct PositionSelector
    def match_node(node : Trees::Node) : Trees::Node?
      node
    end

    def self.kept(simple_selectors : Array(SimpleSelector), size : Int32) : Array(Int32)
      positions = simple_selectors.compact_map(&.as?(PositionSelector))

      (0...size).select { |at| positions.all?(&.at?(at, size)) }
    end

    def matches?(node : Trees::Node, list : Array(Trees::Node)? = nil) : Bool
      place(node, list).try { |at, size| at?(at, size) } || false
    end

    def ranked(list : Array(Trees::Node)) : Set(UInt64)
      listed = of.try { |selectors| list.select { |node| selectors.any?(&.matches?(node)) } } || list

      listed.each_with_index.select { |_, at| at?(at, listed.size) }.map(&.[0].object_id).to_set
    end

    def failure(node : Trees::Node) : Miss
      placed(Miss.new.text("expected ").value(to_s), node)
    end

    def placed(miss : Miss, node : Trees::Node, list : Array(Trees::Node)? = nil) : Miss
      counted = of.try(&.join(", ", &.text))
      at, size = place(node, list) || return miss.text(" but it doesn't match ").value(counted || "")

      miss.text(" but it is ").value("#{at + 1}").text(" of ").value("#{size}")
      counted.try { |text| miss.text(" ").value(text) }

      miss
    end

    private def place(node : Trees::Node, list : Array(Trees::Node)? = nil) : {Int32, Int32}?
      return node.item_place if list.nil? && of.nil?

      listed = list || node.siblings
      of.try do |selectors|
        return nil unless selectors.any?(&.matches?(node))

        listed = listed.select { |sibling| selectors.any?(&.matches?(sibling)) }
      end

      at = listed.index(&.same?(node)) || return nil

      {at, listed.size}
    end
  end
end
