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
      before = node.values.size
      Tree.fill(node.values, node.node_type)

      node.values.size != before
    end

    def build(
      node_type : Schemas::NodeType, owner : Node, attribute : String,
      block : Position? = nil,
      filled : Bool = false,
      attachment : Attachment? = nil,
    ) : Node
      object = {} of String => NodeValue
      Tree.fill(object, node_type) if filled
      item = owner.next_number(attribute) if block

      node = Node.new(node_type, object, name, owner, attribute, item)
      node.top = owner if owner.root?
      block.try { |position| node.add_block(position) }
      node.built = true
      node.built_by = building_rank
      node.attachment = attachment
      node.index = nodes.size
      owner.add_child(node)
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
      return owner.remove_children(attribute, taken) unless first.item

      owner.remove_children(attribute, [first])
      owner.keep_numbers(attribute)
      owner.remove_children(attribute, taken)
      owner.restart_numbers(attribute) if owner.values[attribute]?.as?(Array(Node)).try(&.empty?)
    end

    def copy : Tree
      return Tree.empty(name, schema) unless rooted?

      copies = {} of UInt64 => Node
      copied = root.copy(nil, copies)
      copies.each_value(&.copy_refs(copies))
      Tree.new(copied, name, schema).tap(&.source=(source))
    end

    def root_node : Node?
      return nil unless rooted?

      @root_node ||= root.tap { |held| held.children.each(&.owner = held) }
    end
  end
end
