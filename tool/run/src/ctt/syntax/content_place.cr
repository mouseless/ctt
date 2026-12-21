module Ctt::Syntax
  struct ContentPlace
    @holder : Trees::Node? = nil

    protected setter holder : Trees::Node?

    def at(holder : Trees::Node, context : Functions::Context) : ContentPlace
      part = kept.try { |found| found if found.simple_selectors.any?(&.computed?) }
      copy = part ? copy_with(kept: part.copy_with(simple_selectors: part.simple_selectors.map(&.bound(context)))) : dup
      copy.holder = holder

      copy
    end

    def picked(list : Array(T)) : Set(Int32) forall T
      picked = Set(Int32).new
      each_picked(list) { |at| picked << at }

      picked
    end

    def picks_any?(list : Array(T)) : Bool forall T
      each_picked(list) { return true }

      false
    end

    private def each_picked(list : Array(T), & : Int32 ->) : Nil forall T
      id = key
      return list.each_with_index { |item, at| yield at if item.keyed_by?(id) } if entries && id
      part = kept || return list.size.times { |at| yield at }
      if part.simple_selectors.none?(Selectors::PositionSelector)
        compound = Compound.new(part.simple_selectors, part.position)

        return list.each_with_index { |item, at| yield at if item.picked_by?(compound, @holder) }
      end
      nodes = list.compact_map(&.ranked_among.as(Trees::Node?))
      positions = part.simple_selectors.compact_map(&.as?(Selectors::PositionSelector))
      ranks = positions.map { |position| {position, position.ranked(nodes)} }
      compound = Compound.new(part.simple_selectors.reject(Selectors::PositionSelector), part.position)

      list.each_with_index do |item, at|
        placed = ranks.all? { |position, ranked| item.placed_by?(position, ranked, at, list.size) }
        yield at if placed && item.picked_by?(compound, @holder)
      end
    end

    def reaches?(node : Trees::Node) : Bool
      if kept
        attribute_key = node.node_type.attribute_key(attribute) || return false
        attachments = node.attachments(attribute_key) || return true

        return picks_any?(attachments)
      end

      key = self.key || return true
      attribute_key = node.node_type.attribute_key(attribute) || return false
      if node.tree_name.is_a?(Trees::TreeName::Target)
        return !node.keys_by_source(attribute_key) { |found| key.key?(found) }.empty?
      end

      node.held(attribute_key).any? { |item| item.key_text.try { |found| key.key?(found) } }
    end
  end
end
