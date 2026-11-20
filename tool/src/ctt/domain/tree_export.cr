module Ctt::Domain
  # A tree's JSON as exported: a hash of child nodes an object keyed by each
  # node's ID, which the node then leaves out.
  class TreeExport
    @by_json : Hash(UInt64, Node)

    def initialize(@schema : Schema, nodes : Array(Node))
      @by_json = nodes.index_by(&.json.object_id)
    end

    def exported(object : Hash(String, JSON::Any), node_type : NodeType) : Hash(String, JSON::Any)
      object.to_h do |field, value|
        child = @schema.held(node_type, field)
        next {field, value} unless child

        items = value.as_a?
        next {field, exported(value, child)} unless items
        next {field, JSON::Any.new(keyed(items, child))} if node_type.hash?(field)

        {field, JSON::Any.new(items.map { |item| exported(item, child) })}
      end
    end

    private def exported(value : JSON::Any, node_type : NodeType) : JSON::Any
      value.as_h?.try { |node| JSON::Any.new(exported(node, node_type)) } || value
    end

    private def keyed(items : Array(JSON::Any), node_type : NodeType) : Hash(String, JSON::Any)
      items.each_with_object({} of String => JSON::Any) do |item, entries|
        object = item.as_h? || next
        node = @by_json[object.object_id]? || next
        exported = exported(object, node_type)
        node_type.id_field.try { |id| exported.delete(id) }
        entries[node.id.text] = JSON::Any.new(exported)
      end
    end
  end
end
