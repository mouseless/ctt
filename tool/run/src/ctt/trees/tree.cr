module Ctt::Trees
  class Tree
    @root_node : Node? = nil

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

    def copy : Tree
      read = schema || return Tree.empty(name)

      Tree.from_json(JSON.parse(json.to_json), read, name).tap(&.source=(source))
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
  end
end
