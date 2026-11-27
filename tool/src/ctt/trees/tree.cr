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

    @root_node : Node? = nil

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

    def root_node : Node?
      @root_node ||= schema.try do |read|
        Node.new(read.root, json, name).tap do |root|
          root.root = true
          root.children = roots
          roots.each(&.owner = root)
        end
      end
    end

    def copy : Tree
      read = schema || return Tree.empty(name)

      Tree.from_json(JSON.parse(json.to_json), read, name).tap(&.source=(source))
    end

    def build(
      node_type : Schemas::NodeType, owner : Node, attribute : String,
      block : Position? = nil,
      filled : Bool = false,
    ) : Node
      object = {} of String => JSON::Any
      Tree.fill(object, node_type) if filled
      if block
        item = owner.next_number(attribute)
        list = owner.json[attribute]?.try(&.as_a?) || [] of JSON::Any
        owner.json[attribute] = JSON::Any.new(list << JSON::Any.new(object))
      else
        owner.json[attribute] = JSON::Any.new(object)
      end

      node = Node.new(node_type, object, name, owner, attribute, item)
      node.roots = roots if owner.root?
      block.try { |position| node.blocks << position }
      node.built = true
      node.index = nodes.size
      owner.children << node
      owner.children_changed
      nodes << node

      node
    end

    def remove(nodes : Array(Node)) : Nil
      nodes.each { |node| node.self_and_descendants.each(&.removed=(true)) }
      nodes.group_by { |node| {node.owner, node.attribute} }.each do |(owner, attribute), taken|
        holder = owner || root_node
        detach(holder, attribute, taken) if holder && attribute
      end

      nodes.each { |node| node.self_and_descendants.each(&.unreference) }
    end

    private def detach(owner : Node, attribute : String, taken : Array(Node)) : Nil
      first = taken.first
      owner.children.delete(first)
      owner.children_changed
      return owner.json.delete(attribute) unless first.item

      owner.keep_numbers(attribute)
      gone = taken.to_set(&.object_id)
      owner.children.reject! { |child| gone.includes?(child.object_id) }
      entries = taken.to_set(&.json.object_id)
      held = owner.json[attribute]?.try(&.as_a?)
      held.try(&.reject! { |entry| entry.as_h?.try { |json| entries.includes?(json.object_id) } || false })
      owner.restart_numbers(attribute) if held.try(&.empty?)
    end
  end
end
