module Ctt::Imports
  class TreeReader
    def initialize(
      @schema : Schemas::Schema,
      @name : Trees::TreeName,
      @read : Hash(UInt64, Trees::Node)? = nil,
    )
    end

    def tree(content : Trees::Value, & : Trees::Node ->) : Trees::Tree
      root_type = @schema.root
      object = object(content, root_type)
      root = Trees::Node.new(root_type, values(object, root_type), @name)
      held(root, object, nil)
      yield root

      Trees::Tree.new(root, @name, @schema)
    end

    def child(owner : Trees::Node, attribute_key : String) : Trees::Node
      attribute = owner.node_type.attribute(attribute_key).not_nil!
      empty = Trees::Value.new({} of String => Trees::Value)

      node(@schema.node_types(attribute).first, empty, owner, attribute_key, nil)
    end

    private def node(
      node_type : Schemas::NodeType, value : Trees::Value, owner : Trees::Node?,
      attribute : String,
      item : Int32?,
    ) : Trees::Node
      object = object(value, node_type)
      node = Trees::Node.new(node_type, values(object, node_type), @name, owner, attribute, item)
      @read.try { |by_object| by_object[object.object_id] = node }
      held(node, object, node)

      node
    end

    private def object(item : Trees::Value, node_type : Schemas::NodeType) : Hash(String, Trees::Value)
      object = item.as_h
      attributes = node_type.attributes
      object.reject! do |attribute_key, value|
        next true unless attributes.has_key?(attribute_key)

        value.none? && !attributes[attribute_key].takes_null?
      end
      Trees::Tree.defaults(node_type) { |attribute_key, value| object[attribute_key] ||= value.clone }

      object
    end

    private def values(object : Hash(String, Trees::Value), node_type : Schemas::NodeType) : Trees::NodeValues
      object.each_with_object(Trees::NodeValues.new(node_type, object.size)) do |(attribute_key, value), values|
        attribute = node_type.attribute(attribute_key)
        if attribute && attribute.holds_nodes? && (!attribute.collection.single? || held?(attribute, value))
          values[attribute_key] = Trees::Items.new
        else
          values[attribute_key] = attribute.try { |held| Trees::Node.held_form(held, held.held_value(value)) } || value
        end
      end
    end

    private def held(node : Trees::Node, object : Hash(String, Trees::Value), owner : Trees::Node?) : Nil
      node_type = node.node_type
      values = node.values
      object.each do |attribute_key, value|
        attribute = node_type.attribute(attribute_key) || next
        next unless @schema.held?(attribute)

        items = @schema.held_items(attribute, value)
        if attribute.collection.single?
          child = items.first.node_type
          next values[attribute_key] = node(child, value, owner, attribute_key, nil) if child

          values.delete(attribute_key) unless attribute.union
          next
        end

        if attribute.union
          next values[attribute_key] = Trees::Items.new(items.map { |item| item(attribute, item, owner) })
        end

        nodes = [] of Trees::Item
        items.each do |item|
          child = item.node_type || next
          nodes << node(child, keyed(item), owner, attribute_key, nodes.size + Trees::Id::FIRST_NUMBER)
        end
        values[attribute_key] = Trees::Items.new(nodes)
      end
      node.children_changed
    end

    private def held?(attribute : Attributes::Attribute, value : Trees::Value) : Bool
      !attribute.union || !@schema.held_type(attribute, value).nil?
    end

    private def item(attribute : Attributes::Attribute, item : Schemas::HeldItem, owner : Trees::Node?) : Trees::Item
      child = item.node_type || return Trees::Entry.new(attribute.held_item(item.value), item.key)

      node(child, keyed(item), owner, attribute.key, item.place + Trees::Id::FIRST_NUMBER)
    end

    private def keyed(item : Schemas::HeldItem) : Trees::Value
      key = item.key || return item.value
      item.node_type.try(&.id_attribute_key).try { |id| item.value.as_h[id] = Trees::Value.new(key) }

      item.value
    end
  end
end
