module Ctt::Domain
  class Tree
    record WrongReference, node : Node, field : String, target : Node

    getter json : Hash(String, JSON::Any)
    getter roots : Array(Node)
    getter nodes : Array(Node)
    getter wrong_references = [] of WrongReference
    property source = ""
    property schema : Schema? = nil
    @root_node : Node? = nil

    def initialize(@json : Hash(String, JSON::Any), @roots : Array(Node))
      roots.each(&.roots=(roots))
      @nodes = roots.flat_map(&.self_and_descendants)
      @nodes.each_with_index { |node, index| node.index = index }
      resolve_references
    end

    private def resolve_references : Nil
      return if nodes.all?(&.node_type.references.empty?)

      by_id = nodes.index_by(&.ref_id)
      nodes.each do |node|
        node.node_type.references.each_key do |field|
          value = node.json[field]? || next
          ids = value.as_a?.try(&.compact_map(&.as_s?)) || [value.as_s? || next]
          targets = ids.compact_map { |id| by_id[id]? }.uniq
          pointed = node.node_type.references[field]
          targets.each do |target|
            @wrong_references << WrongReference.new(node, field, target) unless target.node_type.name == pointed
          end

          if value.as_a?
            node.json[field] = JSON::Any.new(Node.ref_ids(targets))
          elsif targets.empty?
            node.json.delete(field)
          end

          node.link(field, targets)
        end
      end
    end

    def root_node : Node?
      @root_node ||= schema.try do |read|
        Node.new(read.root, json).tap do |root|
          root.root = true
          root.children = roots
          roots.each(&.owner = root)
        end
      end
    end

    def self.empty : Tree
      new({} of String => JSON::Any, [] of Node)
    end

    def self.from_json(json : JSON::Any, schema : Schema) : Tree
      root = json.as_h
      declared(root, schema.root)
      fill(root, schema.root)
      new(root, children(root, schema.root, schema, nil)).tap(&.schema=(schema))
    end

    def copy : Tree
      read = schema || return Tree.empty

      Tree.from_json(JSON.parse(json.to_json), read).tap(&.source=(source))
    end

    private def self.node(
      node_type : NodeType,
      json : JSON::Any,
      schema : Schema,
      owner : Node?,
      attribute : String?,
      item : Int32? = nil,
    ) : Node
      object = json.as_h
      declared(object, node_type)
      fill(object, node_type)
      node = Node.new(node_type, object, owner, attribute, item)
      node.children.concat(children(object, node_type, schema, node))

      node
    end

    private def self.children(
      object : Hash(String, JSON::Any),
      node_type : NodeType,
      schema : Schema,
      owner : Node?,
    ) : Array(Node)
      listed = node_type.children.flat_map do |field, child|
        listed(object, field, schema.node_types[child]) if node_type.hash?(field)
        items = object[field]?.try(&.as_a?) || [] of JSON::Any
        items.map_with_index { |item, index| node(schema.node_types[child], item, schema, owner, field, index) }
      end

      single = node_type.nodes.compact_map do |field, child|
        object[field]?.try(&.as_h?).try do |item|
          node(schema.node_types[child], JSON::Any.new(item), schema, owner, field)
        end
      end

      listed + single
    end

    private def self.listed(object : Hash(String, JSON::Any), field : String, node_type : NodeType) : Nil
      entries = object[field]?.try(&.as_h?) || return
      object[field] = JSON::Any.new(entries.compact_map do |key, value|
        node = value.as_h? || next
        node_type.id_field.try { |id| node[id] = JSON::Any.new(key) }

        JSON::Any.new(node)
      end)
    end

    def build(
      node_type : NodeType,
      owner : Node,
      attribute : String,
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

      node = Node.new(node_type, object, owner, attribute, item)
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
      nodes.each { |node| node.self_and_descendants.each(&.attached=(false)) }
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

    private def self.declared(object : Hash(String, JSON::Any), node_type : NodeType) : Nil
      object.reject! { |field, value| value.raw.nil? || !node_type.fields.includes?(field) }
    end

    protected def self.fill(object : Hash(String, JSON::Any), node_type : NodeType) : Nil
      node_type.defaults.each do |field, value|
        next if field == node_type.id_field

        object[field] ||= JSON.parse(value.to_json) if node_type.required.has_key?(field)
      end
    end

    def to_json_any : JSON::Any
      read = schema || return JSON::Any.new(json)

      JSON::Any.new(TreeExport.new(read, nodes).exported(json, read.root))
    end
  end
end
