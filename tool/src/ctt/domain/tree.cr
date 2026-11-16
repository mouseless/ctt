module Ctt::Domain
  # The run's data: the JSON as read, defaults filled in, its nodes found
  # through the schema's node types and children.
  class Tree
    JSON_NULL    = "null"
    JSON_INTEGER = "integer"
    JSON_NUMBER  = "number"

    getter json : Hash(String, JSON::Any)
    getter roots : Array(Node)
    # Every node, owners before their children.
    getter nodes : Array(Node)
    # The file the tree came from, for errors about its data.
    property source = ""
    # What read it, so it can be read again as a copy.
    property schema : Schema? = nil

    # `at` is where the JSON came from, for a ref's errors.
    def initialize(@json : Hash(String, JSON::Any), @roots : Array(Node), at : Position | String = "")
      roots.each(&.roots=(roots))
      @nodes = roots.flat_map(&.self_and_descendants)
      @nodes.each_with_index { |node, index| node.index = index }
      resolve_references(at)
    end

    # A ref names a node by its ref ID, a list of refs one per item; one
    # naming two nodes (overloads) is an error, one naming nothing is
    # dropped, as `none` would.
    private def resolve_references(at : Position | String) : Nil
      by_id = nodes.group_by(&.ref_id)
      nodes.each do |node|
        node.node_type.references.each_key do |field|
          value = node.json[field]? || next
          ids = value.as_a?.try(&.compact_map(&.as_s?)) || [value.as_s? || next]
          targets = ids.compact_map { |id| target(by_id, id, field, at) }
          if value.as_a?
            node.json[field] = JSON::Any.new(targets.map { |target| JSON::Any.new(target.ref_id) })
          elsif targets.empty?
            node.json.delete(field)
          end
          node.link(field, targets)
        end
      end
    end

    private def target(by_id : Hash(String, Array(Node)), id : String, field : String, at : Position | String) : Node?
      found = by_id[id]? || return nil
      if found.size > 1
        raise AmbiguousRefError.new(at, id, found.size, found.first.node_type.keyword, Naming.kebab(field))
      end

      found.first
    end

    def self.empty : Tree
      new({} of String => JSON::Any, [] of Node)
    end

    def self.read(text : String, shown : String, schema : Schema) : Tree
      from_json(JSON.parse(text), schema, shown)
    rescue error : JSON::ParseException
      raise Diagnostics::InvalidJsonError.new(
        Position.new(shown, error.line_number, error.column_number),
        error.message.to_s,
      )
    rescue error : ArgumentError
      raise Diagnostics::TreeError.new(shown, error.message.to_s)
    end

    def self.from_json(json : JSON::Any, schema : Schema, at : Position | String = "") : Tree
      root = json.as_h
      declared(root, schema.root)
      fill(root, schema.root)
      new(root, children(root, schema.root, schema, nil), at).tap(&.schema=(schema))
    end

    # Every value whose JSON type its attribute doesn't take: the attribute,
    # the types it takes and the type given. A `null` is missing, and an
    # attribute the node type doesn't declare is never read.
    def self.mismatches(json : JSON::Any, schema : Schema) : Array({String, Array(String), String})
      found = [] of {String, Array(String), String}
      json.as_h?.try { |root| mismatches(root, schema.root, schema, found) }

      found
    end

    private def self.mismatches(
      object : Hash(String, JSON::Any),
      node_type : NodeType,
      schema : Schema,
      found : Array({String, Array(String), String}),
    ) : Nil
      object.each do |field, value|
        given = json_type(value) || next
        types = (node_type.types[field]? || [] of String) - [JSON_NULL]
        found << {Naming.kebab(field), types, shown(given)} unless takes?(types, given)
        node_type.items[field]?.try do |item_types|
          value.as_a?.try &.each do |item|
            item_given = json_type(item) || next
            found << {Naming.kebab(field), item_types, shown(item_given)} unless takes?(item_types, item_given)
          end
        end

        held(node_type, field, value, schema).each { |child, node| mismatches(node, child, schema, found) }
      end
    end

    # The lists of a JSON tree holding an ID twice, each by its attribute
    # and the ID, as a list is a map keyed by ID.
    def self.duplicates(json : JSON::Any, schema : Schema) : Array({String, String})
      found = [] of {String, String}
      json.as_h?.try { |root| duplicates(root, schema.root, schema, found) }

      found
    end

    private def self.duplicates(
      object : Hash(String, JSON::Any),
      node_type : NodeType,
      schema : Schema,
      found : Array({String, String}),
    ) : Nil
      object.each do |field, value|
        held = held(node_type, field, value, schema)
        seen = Set(String).new
        held.each do |child, node|
          id = child.given_id(node) || next
          found << {Naming.kebab(field), id} unless value.as_a?.nil? || seen.add?(id)
        end
        held.each { |child, node| duplicates(node, child, schema, found) }
      end
    end

    # The child nodes a field holds, one or a list, each with its node type.
    private def self.held(
      node_type : NodeType,
      field : String,
      value : JSON::Any,
      schema : Schema,
    ) : Array({NodeType, Hash(String, JSON::Any)})
      name = node_type.children.find(&.[0].==(field)).try(&.[1]) || node_type.nodes[field]?
      return [] of {NodeType, Hash(String, JSON::Any)} unless name

      (value.as_a? || [value]).compact_map { |item| item.as_h?.try { |node| {schema.node_types[name], node} } }
    end

    # Whether types a schema lists take a JSON type: an integer is a number;
    # no types take anything.
    private def self.takes?(types : Array(String), given : String) : Bool
      types.empty? || types.includes?(given) || (given == JSON_INTEGER && types.includes?(JSON_NUMBER))
    end

    # A whole number is named a number, as a sheet's is.
    private def self.shown(given : String) : String
      given == JSON_INTEGER ? JSON_NUMBER : given
    end

    private def self.json_type(value : JSON::Any) : String?
      case value.raw
      when Nil    then nil
      when Bool   then "boolean"
      when Int    then JSON_INTEGER
      when Float  then JSON_NUMBER
      when String then "string"
      when Array  then "array"
      else             "object"
      end
    end

    # The tree as it stands, read again: the same nodes at the same
    # indexes, sharing nothing.
    def copy : Tree
      read = schema || return Tree.empty

      Tree.from_json(JSON.parse(json.to_json), read).tap(&.source=(source))
    end

    # A node in its owner's `attribute`, the `item`th of a list.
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

    # A child node a rule builds in `owner`'s `attribute`, placed last in the
    # tree's order, its required defaults filled in only when `filled`, as
    # `auto` builds it; with a `block`, an item that block adds to the list
    # there.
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
      block.try { |position| node.blocks << position }
      node.built = true
      node.index = nodes.size
      owner.children << node
      owner.children_changed
      nodes << node

      node
    end

    # Takes a child node out of its owner, its JSON too, a list's item keeping
    # its number taken; it keeps its place in `nodes`, so indexes stay as
    # they were.
    private def detach(node : Node) : Nil
      node.self_and_descendants.each(&.attached=(false))
      owner = node.owner || return
      attribute = node.attribute || return
      owner.children.delete(node)
      owner.children_changed
      return owner.json.delete(attribute) unless node.item

      owner.keep_numbers(attribute)
      owner.json[attribute]?.try(&.as_a?).try(&.reject! { |entry| entry.as_h?.try(&.same?(node.json)) })
    end

    # Takes a child node out of the tree for good, as `remove()`, `empty` or
    # `none` does: detached, and dropped from every ref naming it or a node
    # under it.
    def remove(node : Node) : Nil
      detach(node)
      node.self_and_descendants.each(&.unreference)
    end

    # Only what the node type declares is read; a `null` is missing.
    private def self.declared(object : Hash(String, JSON::Any), node_type : NodeType) : Nil
      object.reject! { |field, value| value.raw.nil? || !node_type.fields.includes?(field) }
    end

    # A required attribute's default, where a value is missing; an optional
    # one waits for `auto`, and a missing ID is generated instead. Each is
    # copied, so no two nodes share an array.
    protected def self.fill(object : Hash(String, JSON::Any), node_type : NodeType) : Nil
      node_type.defaults.each do |field, value|
        next if field == node_type.id_field

        object[field] ||= JSON.parse(value.to_json) if node_type.required.has_key?(field)
      end
    end

    # The tree as exported.
    def to_json_any : JSON::Any
      JSON::Any.new(json)
    end
  end
end
