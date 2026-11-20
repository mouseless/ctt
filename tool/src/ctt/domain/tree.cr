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

    def initialize(@json : Hash(String, JSON::Any), @roots : Array(Node))
      roots.each(&.roots=(roots))
      @nodes = roots.flat_map(&.self_and_descendants)
      @nodes.each_with_index { |node, index| node.index = index }
      resolve_references
    end

    # A ref names a node by its ref ID, which names one node, as a node's
    # children each have their own ID; a list of refs is a map keyed by it,
    # each node once, and a ref naming nothing is dropped, as `none` would.
    private def resolve_references : Nil
      by_id = nodes.index_by(&.ref_id)
      nodes.each do |node|
        node.node_type.references.each_key do |field|
          value = node.json[field]? || next
          ids = value.as_a?.try(&.compact_map(&.as_s?)) || [value.as_s? || next]
          targets = ids.compact_map { |id| by_id[id]? }.uniq
          if value.as_a?
            node.json[field] = JSON::Any.new(targets.map { |target| JSON::Any.new(target.ref_id) })
          elsif targets.empty?
            node.json.delete(field)
          end
          node.link(field, targets)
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
      declared(root, schema.root)
      fill(root, schema.root)
      new(root, children(root, schema.root, schema, nil)).tap(&.schema=(schema))
    end

    # Every value whose JSON type its attribute doesn't take: the attribute,
    # the types it takes and the value given, as a message names it. A
    # `null` is missing, and an attribute the node type doesn't declare is
    # never read.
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
        next if value.raw.nil?
        if child = node_type.held(field).try { |name| schema.node_types[name] }
          next held_mismatches(node_type, field, value, child, schema, found)
        end

        types = (node_type.types[field]? || [] of String) - [JSON_NULL]
        found << {Naming.kebab(field), types, shown(value, types)} unless takes?(types, value)
        node_type.items[field]?.try do |item_types|
          (value.as_a? || value.as_h?.try(&.values)).try &.each do |item|
            found << {Naming.kebab(field), item_types, shown(item, item_types)} unless takes?(item_types, item)
          end
        end
      end
    end

    # A child node is an object, a list of them an array and a hash of them
    # an object; each node is checked in turn, and a `null` among them is
    # no node.
    private def self.held_mismatches(
      node_type : NodeType,
      field : String,
      value : JSON::Any,
      child : NodeType,
      schema : Schema,
      found : Array({String, Array(String), String}),
    ) : Nil
      items = [value]
      if node_type.list?(field)
        collection = node_type.hash?(field) ? "object" : "array"
        items = node_type.hash?(field) ? value.as_h?.try(&.values) : value.as_a?
        return found << {Naming.kebab(field), [collection], shown(value, [collection])} unless items
      end

      items.each do |item|
        if object = item.as_h?
          next mismatches(object, child, schema, found)
        end

        found << {Naming.kebab(field), [child.keyword], shown(item, [child.keyword])}
      end
    end

    # The child nodes of a JSON tree holding an ID another child node of
    # their node holds, as a ref ID names one node: each by its attribute,
    # the ID, and the attribute holding the first, nil in the same list.
    def self.duplicates(json : JSON::Any, schema : Schema) : Array({String, String, String?})
      found = [] of {String, String, String?}
      json.as_h?.try { |root| duplicates(root, schema.root, schema, found) }

      found
    end

    private def self.duplicates(
      object : Hash(String, JSON::Any),
      node_type : NodeType,
      schema : Schema,
      found : Array({String, String, String?}),
    ) : Nil
      holders = {} of String => String
      object.each do |field, value|
        held = held(node_type, field, value, schema)
        held.each do |child, node|
          id = child.given_id(node) || next
          if holder = holders[id]?
            found << {Naming.kebab(field), id, holder == field ? nil : Naming.kebab(holder)}
          else
            holders[id] = field
          end
        end
        held.each { |child, node| duplicates(node, child, schema, found) }
      end
    end

    private def self.held(
      node_type : NodeType,
      field : String,
      value : JSON::Any,
      schema : Schema,
    ) : Array({NodeType, Hash(String, JSON::Any)})
      name = node_type.children.find(&.[0].==(field)).try(&.[1]) || node_type.nodes[field]?
      return [] of {NodeType, Hash(String, JSON::Any)} unless name

      items = node_type.hash?(field) ? value.as_h?.try(&.values) : value.as_a?
      (items || [value]).compact_map { |item| item.as_h?.try { |node| {schema.node_types[name], node} } }
    end

    # An integer is a number; no types take anything.
    private def self.takes?(types : Array(String), value : JSON::Any) : Bool
      given = json_type(value) || return true

      types.empty? || types.includes?(given) || (given == JSON_INTEGER && types.includes?(JSON_NUMBER))
    end

    # A value as a message names it, as a sheet's is: a whole number a
    # number, a fraction given an integer itself, and `null` as written.
    private def self.shown(value : JSON::Any, types : Array(String)) : String
      given = json_type(value) || return JSON_NULL
      return value.to_s if given == JSON_NUMBER && types.includes?(JSON_INTEGER)

      Naming.article(given == JSON_INTEGER ? JSON_NUMBER : given)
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

    # A hash of child nodes, keyed by ID, read as the list it is until it's
    # exported, each key its node's ID, which a node type declaring none
    # drops, as any ID in the tree.
    private def self.listed(object : Hash(String, JSON::Any), field : String, node_type : NodeType) : Nil
      entries = object[field]?.try(&.as_h?) || return
      object[field] = JSON::Any.new(entries.compact_map do |key, value|
        node = value.as_h? || next
        node_type.id_field.try { |id| node[id] = JSON::Any.new(key) }

        JSON::Any.new(node)
      end)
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

    # The node keeps its place in `nodes`, so indexes stay as they were.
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

    # The tree as exported: a hash of child nodes an object keyed by each
    # node's ID, which the node then leaves out.
    def to_json_any : JSON::Any
      read = schema || return JSON::Any.new(json)
      by_json = nodes.index_by(&.json.object_id)

      JSON::Any.new(exported(json, read.root, read, by_json))
    end

    private def exported(
      object : Hash(String, JSON::Any),
      node_type : NodeType,
      read : Schema,
      by_json : Hash(UInt64, Node),
    ) : Hash(String, JSON::Any)
      object.to_h do |field, value|
        child = node_type.held(field).try { |name| read.node_types[name] }
        next {field, value} unless child

        items = value.as_a?
        next {field, exported(value, child, read, by_json)} unless items
        next {field, JSON::Any.new(keyed(items, child, read, by_json))} if node_type.hash?(field)

        {field, JSON::Any.new(items.map { |item| exported(item, child, read, by_json) })}
      end
    end

    private def exported(
      value : JSON::Any,
      node_type : NodeType,
      read : Schema,
      by_json : Hash(UInt64, Node),
    ) : JSON::Any
      value.as_h?.try { |node| JSON::Any.new(exported(node, node_type, read, by_json)) } || value
    end

    private def keyed(
      items : Array(JSON::Any),
      node_type : NodeType,
      read : Schema,
      by_json : Hash(UInt64, Node),
    ) : Hash(String, JSON::Any)
      items.each_with_object({} of String => JSON::Any) do |item, entries|
        object = item.as_h? || next
        node = by_json[object.object_id]? || next
        exported = exported(object, node_type, read, by_json)
        node_type.id_field.try { |id| exported.delete(id) }
        entries[node.id.text] = JSON::Any.new(exported)
      end
    end
  end
end
