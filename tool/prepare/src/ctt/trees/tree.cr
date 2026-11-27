module Ctt::Trees
  class Tree
    record WrongReference, node : Node, attribute : Attributes::Attribute, target : Node

    def self.empty(name : TreeName) : Tree
      new({} of String => JSON::Any, [] of Node, name)
    end

    def self.from_json(json : JSON::Any, schema : Schemas::Schema, name : TreeName) : Tree
      root = json.as_h
      declared(root, schema.root)
      fill(root, schema.root)
      new(root, children(root, schema.root, schema, nil, name), name).tap(&.schema=(schema))
    end

    private def self.node(
      node_type : Schemas::NodeType, json : JSON::Any, schema : Schemas::Schema, name : TreeName, owner : Node?,
      attribute : String?,
      item : Int32? = nil,
    ) : Node
      object = json.as_h
      declared(object, node_type)
      fill(object, node_type)
      node = Node.new(node_type, object, name, owner, attribute, item)
      node.children.concat(children(object, node_type, schema, node, name))

      node
    end

    private def self.children(
      object : Hash(String, JSON::Any),
      node_type : Schemas::NodeType,
      schema : Schemas::Schema,
      owner : Node?,
      name : TreeName,
    ) : Array(Node)
      several = [] of Node
      single = [] of Node
      node_type.attributes.each_value do |attribute|
        next unless attribute.attribute_type.node_type?

        child = schema.node_types[attribute.node_type.not_nil!]
        attribute_key = attribute.key
        unless attribute.collection.single?
          listed(object, attribute_key, child) if attribute.collection.hash?
          items = object[attribute_key]?.try(&.as_a?) || [] of JSON::Any
          items.each_with_index do |item, index|
            several << node(child, item, schema, name, owner, attribute_key, index)
          end
        else
          object[attribute_key]?.try(&.as_h?).try do |item|
            single << node(child, JSON::Any.new(item), schema, name, owner, attribute_key)
          end
        end
      end

      several + single
    end

    private def self.listed(
      object : Hash(String, JSON::Any),
      attribute_key : String,
      node_type : Schemas::NodeType,
    ) : Nil
      entries = object[attribute_key]?.try(&.as_h?) || return
      object[attribute_key] = JSON::Any.new(entries.compact_map do |key, value|
        node = value.as_h? || next
        node_type.id_attribute_key.try { |id| node[id] = JSON::Any.new(key) }

        JSON::Any.new(node)
      end)
    end

    private def self.declared(object : Hash(String, JSON::Any), node_type : Schemas::NodeType) : Nil
      object.reject! { |attribute_key, value| value.raw.nil? || !node_type.attributes.has_key?(attribute_key) }
    end

    protected def self.fill(object : Hash(String, JSON::Any), node_type : Schemas::NodeType) : Nil
      node_type.attributes.each_value do |attribute|
        value = attribute.default || next
        next if attribute.key == node_type.id_attribute_key

        object[attribute.key] ||= JSON.parse(value.to_json) if attribute.required?
      end
    end

    getter json : Hash(String, JSON::Any)
    getter roots : Array(Node)
    getter name : TreeName
    getter nodes : Array(Node)
    getter wrong_references = [] of WrongReference
    property source = ""
    property schema : Schemas::Schema? = nil

    def initialize(@json : Hash(String, JSON::Any), @roots : Array(Node), @name : TreeName)
      roots.each(&.roots=(roots))
      @nodes = roots.flat_map(&.self_and_descendants)
      @nodes.each_with_index { |node, index| node.index = index }
      resolve_references
    end

    private def resolve_references : Nil
      return if nodes.none?(&.node_type.attributes.each_value.any?(&.attribute_type.ref?))

      by_id = nodes.index_by(&.ref_id)
      nodes.each do |node|
        node.node_type.attributes.each_value do |attribute|
          next unless attribute.attribute_type.ref?

          pointed = attribute.node_type
          attribute_key = attribute.key
          value = node.json[attribute_key]? || next
          ids = value.as_a?.try(&.compact_map(&.as_s?)) || [value.as_s? || next]
          targets = ids.compact_map { |id| by_id[id]? }.uniq
          targets.each do |target|
            @wrong_references << WrongReference.new(node, attribute, target) unless target.node_type.name == pointed
          end

          if value.as_a?
            node.json[attribute_key] = JSON::Any.new(Node.ref_ids(targets))
          elsif targets.empty?
            node.json.delete(attribute_key)
          end

          node.link(attribute_key, targets)
        end
      end
    end
  end
end
