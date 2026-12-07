module Ctt::Trees
  struct Merge
    def initialize(@schema : Schemas::Schema)
    end

    def merge(base : JSON::Any, patch : JSON::Any) : Nil
      merge_into(base.as_h, patch.as_h, @schema.root)
    end

    private def merge_into(
      base : Hash(String, JSON::Any),
      patch : Hash(String, JSON::Any),
      node_type : Schemas::NodeType,
    ) : Nil
      patch.each do |attribute_key, value|
        attribute = node_type.attribute(attribute_key)
        next if value.raw.nil? && !attribute.try(&.holds_json?)

        child = attribute.try { |held| @schema.node_types[held.node_type.not_nil!] if child_list?(held) }
        if attribute.try(&.collection.hash?)
          base[attribute_key] = merge_hashes(base[attribute_key]?, value, child)
        elsif child
          merged = merge_nodes(list_items(base[attribute_key]?), list_items(value), child)
          base[attribute_key] = JSON::Any.new(merged)
        else
          base[attribute_key] = value
        end
      end
    end

    private def child_list?(attribute : Attributes::Attribute) : Bool
      attribute.attribute_type.node_type? && !attribute.collection.single?
    end

    private def merge_nodes(
      base : Array(JSON::Any),
      patch : Array(JSON::Any),
      node_type : Schemas::NodeType,
    ) : Array(JSON::Any)
      patch.each do |item|
        own = item_id(item, node_type)
        if own && (same = base.find { |existing| item_id(existing, node_type) == own })
          merge_into(same.as_h, item.as_h, node_type)
        else
          base << item
        end
      end

      base
    end

    private def merge_hashes(base : JSON::Any?, patch : JSON::Any, node_type : Schemas::NodeType?) : JSON::Any
      if node_type && !node_type.id_attribute_key
        return JSON::Any.new(hash_items(base) + hash_items(patch))
      end

      merged = base.try(&.as_h?).try(&.dup) || {} of String => JSON::Any
      patch.as_h?.try &.each do |key, entry|
        held = merged[key]?.try(&.as_h?)
        incoming = entry.as_h?
        if node_type && held && incoming
          merge_into(held, incoming, node_type)
        else
          merged[key] = entry
        end
      end

      JSON::Any.new(merged)
    end

    private def hash_items(value : JSON::Any?) : Array(JSON::Any)
      value.try { |held| held.as_a? || held.as_h?.try(&.values) } || [] of JSON::Any
    end

    private def list_items(value : JSON::Any?) : Array(JSON::Any)
      value.try(&.as_a?).try(&.dup) || [] of JSON::Any
    end

    private def item_id(item : JSON::Any, node_type : Schemas::NodeType) : String?
      item.as_h?.try { |object| node_type.given_id(object) }
    end
  end
end
