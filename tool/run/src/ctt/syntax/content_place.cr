module Ctt::Syntax
  struct ContentPlace
    def keeps?(attachments : Array(Trees::Attachment), at : Int32) : Bool
      part = kept || return true
      attachment = attachments[at]
      key = attachment.held_key
      ids, others = key ? part.simple_selectors.partition(Selectors::IdSelector) : {[] of Selectors::SimpleSelector, part.simple_selectors}
      return false unless ids.all? { |id| id.as(Selectors::IdSelector).key?(key.not_nil!) }

      positions, others = others.partition(Selectors::PositionSelector)
      return false unless positions.all? { |position| placed?(position.as(Selectors::PositionSelector), attachments, at) }

      Compound.new(others, part.position).matches?(attachment.anchor)
    end

    private def placed?(position : Selectors::PositionSelector, attachments : Array(Trees::Attachment), at : Int32) : Bool
      return position.at?(at, attachments.size) if attachments[at].attribute

      position.matches?(attachments[at].anchor, attachments.map(&.anchor))
    end

    def reaches?(node : Trees::Node) : Bool
      if kept
        attribute_key = node.node_type.attribute_key(attribute) || return false
        attachments = node.attachments(attribute_key) || return true

        return attachments.each_index.any? { |at| keeps?(attachments, at) }
      end

      key = self.key || return true
      attribute_key = node.node_type.attribute_key(attribute) || return false
      if node.tree_name.is_a?(Trees::TreeName::Target)
        return !node.keys_by_source(attribute_key) { |found| key.key?(found) }.empty?
      end

      node.json[attribute_key]?.try(&.as_h?).try(&.keys.any? { |found| key.key?(found) }) || false
    end
  end
end
