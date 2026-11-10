module Bake::Domain
  # The run's data: the JSON as read, defaults filled in, its nodes found
  # through the schema's kinds and children.
  class Tree
    getter json : Hash(String, JSON::Any)
    getter roots : Array(Node)
    # Every node, owners before their children.
    getter nodes : Array(Node)
    # The file the tree came from, for errors about its data.
    property source = ""
    # What read it, so it can be read again as a copy.
    property schema : Schema? = nil

    def initialize(@json : Hash(String, JSON::Any), @roots : Array(Node))
      @nodes = roots.flat_map(&.self_and_descendants)
      @nodes.each_with_index { |node, index| node.index = index }
      resolve_references
    end

    # A reference names a node's path, as the tree writes it; one naming
    # two nodes (overloads) is an error, one naming nothing stays
    # unresolved.
    private def resolve_references : Nil
      by_id = nodes.group_by(&.path)
      nodes.each do |node|
        node.kind.references.each_key do |field|
          id = node.json[field]?.try(&.as_s?) || next
          found = by_id[id]? || next
          raise AmbiguousReferenceError.new(id, found.size) if found.size > 1

          node.references[Names.id(field)] = found.first
        end
      end
    end

    def self.empty : Tree
      new({} of String => JSON::Any, [] of Node)
    end

    def self.read(text : String, shown : String, schema : Schema) : Tree
      from_json(JSON.parse(text), schema)
    rescue error : JSON::ParseException
      raise Diagnostics::InvalidJsonError.new(
        Position.new(shown, error.line_number, error.column_number),
        error.message.to_s,
      )
    rescue error : ArgumentError
      raise Diagnostics::TreeError.new(shown, error.message.to_s)
    end

    def self.from_json(json : JSON::Any, schema : Schema) : Tree
      root = json.as_h
      fill(root, schema.root)
      new(root, children(root, schema.root, schema, nil)).tap(&.schema=(schema))
    end

    # The tree as it stands, read again: the same nodes at the same
    # indexes, sharing nothing.
    def copy : Tree
      read = schema || return Tree.empty

      Tree.from_json(JSON.parse(json.to_json), read).tap(&.source=(source))
    end

    private def self.node(kind : Kind, json : JSON::Any, schema : Schema, owner : Node?) : Node
      object = json.as_h
      unless object[Node::NAME]?.try(&.as_s?)
        raise UnnamedNodeError.new(kind.keyword)
      end

      fill(object, kind)
      node = Node.new(kind, object, owner)
      node.children.concat(children(object, kind, schema, node))

      node
    end

    private def self.children(
      object : Hash(String, JSON::Any),
      kind : Kind,
      schema : Schema,
      owner : Node?,
    ) : Array(Node)
      kind.children.flat_map do |field, child|
        items = object[field]?.try(&.as_a?) || [] of JSON::Any
        items.map { |item| node(schema.kinds[child], item, schema, owner) }
      end
    end

    # A required attribute's default, where a value is missing; an optional
    # one waits for `auto`. Each is copied, so no two nodes share an array.
    private def self.fill(object : Hash(String, JSON::Any), kind : Kind) : Nil
      kind.defaults.each do |field, value|
        object[field] ||= JSON.parse(value.to_json) if kind.required.has_key?(field)
      end
    end

    # The tree as exported: annotations back in the tree's shape.
    def to_json_any : JSON::Any
      nodes.each(&.finish)
      JSON::Any.new(json)
    end
  end
end
