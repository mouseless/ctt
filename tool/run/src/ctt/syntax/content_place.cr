module Ctt::Syntax
  struct ContentPlace
    @holder : Trees::Node? = nil

    protected setter holder : Trees::Node?

    def at(holder : Trees::Node, context : Functions::Context) : ContentPlace
      part = kept
      copy = part ? copy_with(kept: part.copy_with(simple_selectors: part.simple_selectors.map(&.bound(context)))) : dup
      copy.holder = holder

      copy
    end

    def picked(list : Array(T)) : Set(Int32) forall T
      indices = (0...list.size)
      id = key
      return indices.select { |at| list[at].keyed_by?(id) }.to_set if entries && id
      part = kept || return indices.to_set
      nodes = list.compact_map(&.ranked_among.as(Trees::Node?))
      positions = part.simple_selectors.compact_map(&.as?(Selectors::PositionSelector))
      ranks = positions.map { |position| {position, position.ranked(nodes)} }
      compound = Compound.new(part.simple_selectors.reject(Selectors::PositionSelector), part.position)

      indices.select do |at|
        item = list[at]
        placed = ranks.all? { |position, ranked| item.placed_by?(position, ranked, at, list.size) }
        placed && item.picked_by?(compound, @holder)
      end.to_set
    end

    def reaches?(node : Trees::Node) : Bool
      if kept
        attribute_key = node.node_type.attribute_key(attribute) || return false
        attachments = node.attachments(attribute_key) || return true

        return !picked(attachments).empty?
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
