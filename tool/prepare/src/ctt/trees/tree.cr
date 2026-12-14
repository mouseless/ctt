module Ctt::Trees
  class Tree
    def self.empty(name : TreeName, schema : Schemas::Schema) : Tree
      new(Node.new(schema.root, {} of String => NodeValue, name), name, schema, rooted: false)
    end

    def self.fill(values : Hash(String, NodeValue), node_type : Schemas::NodeType) : Nil
      defaults(node_type) { |attribute_key, value| values[attribute_key] ||= value.clone }
    end

    def self.defaults(node_type : Schemas::NodeType, & : String, Value ->) : Nil
      node_type.attributes.each_value do |attribute|
        value = attribute.default || next
        next if attribute.key == node_type.id_attribute_key

        yield attribute.key, value if attribute.required?
      end
    end

    getter root : Node
    getter name : TreeName
    getter nodes : Array(Node)
    getter wrong_references : Array(CrossLinks::WrongReference)
    getter dangling_references : Array(CrossLinks::DanglingReference)
    getter schema : Schemas::Schema
    property source = ""

    def initialize(
      @root : Node, @name : TreeName, @schema : Schemas::Schema,
      @rooted : Bool = true,
    )
      root.root = true
      roots.each(&.top=(root))
      @nodes = [] of Node
      reindex
      @wrong_references, @dangling_references = CrossLinks::ResolveRefs.new(@nodes).execute
    end

    def roots : Array(Node)
      root.children
    end

    def reindex : Nil
      nodes = [] of Node
      root.each_descendant do |node|
        node.index = nodes.size
        nodes << node
      end
      @nodes = nodes
    end

    def relink : Nil
      @wrong_references, @dangling_references = CrossLinks::ResolveRefs.new(@nodes).execute
    end
  end
end
