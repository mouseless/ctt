module Ctt::Trees
  class Tree
    def self.empty(name : TreeName, schema : Schemas::Schema) : Tree
      new(Node.new(schema.root, NodeValues.new(schema.root), name), name, schema, rooted: false)
    end

    def self.fill(values : NodeValues) : Nil
      defaults(values.node_type) { |attribute_key, value| values[attribute_key] ||= value.clone }
    end

    def self.defaults(node_type : Schemas::NodeType, & : String, Value ->) : Nil
      node_type.defaults.each { |attribute| yield attribute.key, attribute.default.not_nil! }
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
      @wrong_references, @dangling_references = CrossLinks::ResolveRefs.new(@root, @nodes).execute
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
  end
end
