module Ctt::Imports
  class TreeReader
    def initialize(
      @schema : Schemas::Schema,
      @name : Trees::TreeName,
      @read : Hash(UInt64, Trees::Node)? = nil,
    )
    end

    def tree(json : JSON::Any) : Trees::Tree
      root_type = @schema.root
      object = object(json, root_type)
      root = Trees::Node.new(root_type, values(object, root_type), @name)
      held(root, object, nil)

      Trees::Tree.new(root, @name, @schema)
    end

    def child(owner : Trees::Node, attribute_key : String) : Trees::Node
      attribute = owner.node_type.attribute(attribute_key).not_nil!
      empty = JSON::Any.new({} of String => JSON::Any)

      node(@schema.node_types(attribute).first, empty, owner, attribute_key, nil)
    end

    private def node(
      node_type : Schemas::NodeType, json : JSON::Any, owner : Trees::Node?,
      attribute : String,
      item : Int32?,
    ) : Trees::Node
      object = object(json, node_type)
      node = Trees::Node.new(node_type, values(object, node_type), @name, owner, attribute, item)
      @read.try { |by_object| by_object[object.object_id] = node }
      held(node, object, node)

      node
    end

    private def object(json : JSON::Any, node_type : Schemas::NodeType) : Hash(String, JSON::Any)
      object = json.as_h
      object.reject! do |attribute_key, value|
        attribute = node_type.attributes[attribute_key]? || next true

        value.raw.nil? && !attribute.holds_json?
      end
      Trees::Tree.defaults(node_type) { |attribute_key, value| object[attribute_key] ||= JSON.parse(value.to_json) }

      object
    end

    private def values(object : Hash(String, JSON::Any), node_type : Schemas::NodeType) : Hash(String, Trees::NodeValue)
      object.each_with_object({} of String => Trees::NodeValue) do |(attribute_key, value), values|
        attribute = node_type.attribute(attribute_key)
        if attribute && attribute.holds_nodes? && (!attribute.collection.single? || held?(attribute, value))
          values[attribute_key] = Trees::Items.new
        elsif attribute.try(&.takes_json?)
          values[attribute_key] = value.to_value(Trees::NULL)
        else
          values[attribute_key] = value.to_value
        end
      end
    end

    private def held(node : Trees::Node, object : Hash(String, JSON::Any), owner : Trees::Node?) : Nil
      node_type = node.node_type
      values = node.values
      object.each do |attribute_key, value|
        attribute = node_type.attribute(attribute_key) || next
        children = @schema.node_types(attribute)
        next if children.empty?

        if attribute.collection.single?
          child = @schema.held_type(attribute, value)
          next values[attribute_key] = node(child, value, owner, attribute_key, nil) if child

          values.delete(attribute_key) unless attribute.union
          next
        end

        next values[attribute_key] = mixed(attribute, value, owner) if attribute.union

        items = attribute.collection.hash? ? listed(value, children) : value.as_a? || [] of JSON::Any
        values[attribute_key] = Trees::Items.of(items.map_with_index do |entry, index|
          node(children.first, entry, owner, attribute_key, index + Trees::Id::FIRST_NUMBER)
        end)
      end
      node.children_changed
    end

    private def held?(attribute : Attributes::Attribute, value : JSON::Any) : Bool
      !attribute.union || !@schema.held_type(attribute, value).nil?
    end

    private def mixed(attribute : Attributes::Attribute, value : JSON::Any, owner : Trees::Node?) : Trees::Items
      keyed = value.as_h?.try(&.map { |key, entry| {key.as(String?), entry} })
      keyed ||= (value.as_a? || [] of JSON::Any).map { |entry| {nil.as(String?), entry} }

      Trees::Items.new(keyed.map_with_index do |(key, entry), index|
        item(attribute, key, entry, owner, index + Trees::Id::FIRST_NUMBER)
      end)
    end

    private def item(
      attribute : Attributes::Attribute, key : String?, entry : JSON::Any, owner : Trees::Node?,
      index : Int32,
    ) : Trees::Item
      child = @schema.held_type(attribute, entry) || return Trees::Entry.new(entry.to_value, key)
      object = entry.as_h.dup
      key.try { |id| child.id_attribute_key.try { |id_key| object[id_key] = JSON::Any.new(id) } }

      node(child, JSON::Any.new(object), owner, attribute.key, index)
    end

    private def listed(value : JSON::Any, children : Array(Schemas::NodeType)) : Array(JSON::Any)
      entries = value.as_h? || return value.as_a? || [] of JSON::Any
      entries.compact_map do |key, entry|
        node = entry.as_h? || next
        children.first.id_attribute_key.try { |id| node[id] = JSON::Any.new(key) }

        JSON::Any.new(node)
      end
    end
  end
end
