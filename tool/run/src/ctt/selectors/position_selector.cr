module Ctt::Selectors
  class PositionSelector
    def match_node(node : Trees::Node) : Trees::Node?
      node
    end

    def self.kept(simple_selectors : Array(SimpleSelector), size : Int32) : Array(Int32)
      positions = simple_selectors.compact_map(&.as?(PositionSelector))

      (0...size).select { |at| positions.all?(&.at?(at, size)) }
    end

    def key_at?(key : String, node : Trees::Node?, place : {Int32, Int32}? = nil) : Bool
      place ? at?(*place) : false
    end

    def matches?(node : Trees::Node, list : Array(Trees::Node)? = nil) : Bool
      place(node, list).try { |at, size| at?(at, size) } || false
    end

    def ranked(list : Array(Trees::Node)) : Set(UInt64)
      listed = counted(list)

      listed.each_with_index.select { |_, at| at?(at, listed.size) }.map(&.[0].object_id).to_set
    end

    def failure(node : Trees::Node) : Miss
      placed(Miss.new.text("expected ").value(to_s), node)
    end

    def placed(miss : Miss, node : Trees::Node, list : Array(Trees::Node)? = nil) : Miss
      counted = of.try(&.selectors.join(", ", &.text))
      at, size = place(node, list) || return miss.text(" but it doesn't match ").value(counted || "")

      miss.text(" but it is ").value("#{at + 1}").text(" of ").value("#{size}")
      counted.try { |text| miss.text(" ").value(text) }

      miss
    end

    private def counted(list : Array(Trees::Node)) : Array(Trees::Node)
      of.try { |selector| list.select { |node| selector.matches?(node) } } || list
    end

    private def place(node : Trees::Node, list : Array(Trees::Node)? = nil) : {Int32, Int32}?
      return node.item_place if list.nil? && of.nil?

      return nil if of.try { |selector| !selector.matches?(node) }

      listed = counted(list || node.siblings)
      at = listed.index(&.same?(node)) || return nil

      {at, listed.size}
    end
  end
end
