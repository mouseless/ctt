module Ctt::Exports
  class TreeExport
    @by_json : Hash(UInt64, Trees::Node)
    @ids = {} of UInt64 => Trees::Id
    @ref_ids = {} of UInt64 => String

    def initialize(@schema : Schemas::Schema, nodes : Array(Trees::Node))
      @by_json = nodes.index_by(&.json.object_id)
    end

    def exported(object : Hash(String, JSON::Any), node_type : Schemas::NodeType) : Hash(String, JSON::Any)
      node = @by_json[object.object_id]?
      object.each_with_object({} of String => JSON::Any) do |(attribute_key, value), exported|
        if node && node.id.generated? && attribute_key == node_type.id_key
          exported[attribute_key] = JSON::Any.new(id_of(node).text) if referred?(node)
          next
        end

        exported[attribute_key] = exported_value(node, node_type.attribute(attribute_key), value)
      end
    end

    private def exported_value(node : Trees::Node?, attribute : Attributes::Attribute?, value : JSON::Any) : JSON::Any
      return value unless attribute
      return refs(node, attribute, value) if node && attribute.attribute_type.ref?

      child = @schema.node_type(attribute) if attribute.attribute_type.node_type?
      return value unless child

      items = value.as_a?
      return exported(value, child) unless items
      return JSON::Any.new(keyed(items, child)) if attribute.collection.hash?

      JSON::Any.new(items.map { |item| exported(item, child) })
    end

    private def referred?(node : Trees::Node) : Bool
      node.links.referrers.each_value.any?(&.any? { |referrer| !referrer.removed? })
    end

    private def exported(value : JSON::Any, node_type : Schemas::NodeType) : JSON::Any
      value.as_h?.try { |node| JSON::Any.new(exported(node, node_type)) } || value
    end

    private def keyed(items : Array(JSON::Any), node_type : Schemas::NodeType) : Hash(String, JSON::Any)
      items.each_with_object({} of String => JSON::Any) do |item, entries|
        object = item.as_h? || next
        node = @by_json[object.object_id]? || next
        exported = exported(object, node_type)
        node_type.id_attribute_key.try { |id| exported.delete(id) }
        entries[id_of(node).text] = JSON::Any.new(exported)
      end
    end

    private def refs(node : Trees::Node, attribute : Attributes::Attribute, value : JSON::Any) : JSON::Any
      ids = node.referenced(attribute.key).reject(&.removed?).map { |target| JSON::Any.new(ref_id_of(target)) }
      return ids.first? || value if attribute.collection.single?

      JSON::Any.new(ids)
    end

    private def ref_id_of(node : Trees::Node) : String
      return "" if node.root?

      @ref_ids[node.object_id] ||= begin
        Trees::Id.joined(node.owner.try { |held| ref_id_of(held) }, id_of(node).quoted)
      end
    end

    private def id_of(node : Trees::Node) : Trees::Id
      return node.id unless node.id.generated?

      @ids[node.object_id] ||= begin
        place = "#{node.owner.try { |held| ref_id_of(held) }}/#{node.attribute}"
        position(node).try { |at| place += "/#{at}" }

        node.free_id(place)
      end
    end

    private def position(node : Trees::Node) : Int32?
      return nil unless node.item

      items = node.owner.try(&.json[node.attribute]?.try(&.as_a?)) || return nil
      items.index { |item| item.as_h?.try(&.object_id) == node.json.object_id }.try(&.+(Trees::Id::FIRST_NUMBER))
    end
  end
end
