module Ctt::Trees
  class Tree
    @root_node : Node? = nil
    @index : Transforming::NodeIndex? = nil

    getter? rooted : Bool
    property building_rank = -1

    def index : Transforming::NodeIndex
      @index ||= Transforming::NodeIndex.new(nodes, root_node)
    end

    def fill_defaults(node : Node) : Bool
      before = node.json.size
      Tree.fill(node.json, node.node_type)

      node.json.size != before
    end

    def build(
      node_type : Schemas::NodeType, owner : Node, attribute : String,
      block : Position? = nil,
      filled : Bool = false,
      attachment : Attachment? = nil,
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
      block.try { |position| node.add_block(position) }
      node.built = true
      node.built_by = building_rank
      node.attachment = attachment
      node.index = nodes.size
      owner.adopt(node)
      owner.children_changed
      nodes << node
      @index.try(&.add(node))

      node
    end

    def give_id(node : Node, id : String) : Nil
      was = Transforming::NodeIndex.name_key(node)
      node.give_id(id)
      renamed(node, was)
    end

    def renamed(node : Node, was : Int32) : Nil
      @index.try(&.rename(node, was)) if Transforming::NodeIndex.name_key(node) != was
    end

    def remove(nodes : Array(Node)) : Nil
      nodes.each { |node| node.self_and_descendants.each(&.removed=(true)) }
      nodes.each { |node| tried_on(node) }
      nodes.group_by { |node| {node.owner, node.attribute} }.each do |(owner, attribute), taken|
        holder = owner || root_node
        detach(holder, attribute, taken) if holder && attribute
      end

      nodes.each { |node| node.self_and_descendants.each(&.unreference) }
      @index.try { |index| nodes.each { |node| index.remove(node) } }
    end

    private def tried_on(node : Node) : Nil
      owner, attribute, attachment = node.owner, node.attribute, node.attachment
      owner.tried << {attribute, attachment} if owner && attribute && attachment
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
      return Tree.empty(name, schema) unless rooted?

      Tree.from_json(JSON.parse(json.to_json), schema, name).tap(&.source=(source))
    end

    def root_node : Node?
      return nil unless rooted?

      @root_node ||= Node.new(schema.root, json, name).tap do |root|
        root.root = true
        root.children = roots
        roots.each(&.owner = root)
      end
    end
  end
end
