module Ctt::Syntax
  struct ContentPlace
    def reaches?(node : Trees::Node) : Bool
      key = self.key || return true
      attribute_key = node.node_type.attribute_key(attribute) || return false

      node.json[attribute_key]?.try(&.as_h?).try(&.keys.any? { |found| key.key?(found) }) || false
    end
  end
end
