module Ctt::Exports
  class TreeExport
    @by_json : Hash(UInt64, Trees::Node)

    def initialize(@schema : Schemas::Schema, nodes : Array(Trees::Node))
      @by_json = nodes.index_by(&.json.object_id)
    end

    def exported(object : Hash(String, JSON::Any), node_type : Schemas::NodeType) : Hash(String, JSON::Any)
      object.to_h do |attribute_key, value|
        attribute = node_type.attribute(attribute_key)
        child = attribute.try { |held| @schema.node_type(held) if held.attribute_type.node_type? }
        next {attribute_key, value} unless attribute && child

        items = value.as_a?
        next {attribute_key, exported(value, child)} unless items
        next {attribute_key, JSON::Any.new(keyed(items, child))} if attribute.collection.hash?

        {attribute_key, JSON::Any.new(items.map { |item| exported(item, child) })}
      end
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
        entries[node.id.text] = JSON::Any.new(exported)
      end
    end
  end
end
