module Ctt::Domain
  # The tree's shape, read from a JSON Schema: only `$defs`, local `$ref`s,
  # `default`, `type`, `$Mark` and `$Ref` with its `$type` mean anything
  # here.
  class Schema
    DEFS  = "$defs"
    REF   = "$ref"
    LOCAL = "#/$defs/"
    # Between a type and one nested in its `$defs`, as a name joins them.
    NESTED     = "--"
    PROPERTIES = "properties"
    ITEMS      = "items"
    DEFAULT    = "default"
    REQUIRED   = "required"
    TYPE       = "type"
    ENUM       = "enum"
    ANY_OF     = "anyOf"
    ONE_OF     = "oneOf"
    ANY_KEY    = "additionalProperties"
    ROOT       = "(root)"
    ROOT_SHOWN = ":root"

    # The JSON types a check names; `null` makes an attribute optional.
    NULL_TYPE    = "null"
    INTEGER_TYPE = "integer"
    NUMBER_TYPE  = "number"
    STRING_TYPE  = "string"
    BOOLEAN_TYPE = "boolean"

    # The only type an ID takes.
    ID_TYPE   = "string"
    LIST_TYPE = "array"
    HASH_TYPE = "object"

    # The language's own mark type, as a property refers to it.
    MARK = "#/$defs/$Mark"
    # What `$Mark` alone holds: it's `mark(true)`.
    MARK_TYPE = BOOLEAN_TYPE

    # The language's own ref type, the node type it points at, and the JSON
    # type of the ref ID it holds.
    REF_DEF       = "#/$defs/$Ref"
    REF_NODE_TYPE = "$type"
    REF_TYPE      = "string"

    getter root : NodeType
    getter node_types : Hash(String, NodeType)
    # What a schema file declares that the language refuses, every one.
    getter errors = [] of Error

    # The attribute holding a node's ID, as a sheet names it.
    getter id : String

    def initialize(@root : NodeType, @node_types : Hash(String, NodeType), @id : String)
    end

    def self.from_json(json : JSON::Any, file : String, id : String) : Schema
      external(json).try { |ref| raise ExternalRefError.new(file, ref) }

      defs = defs(json)
      names = defs.keys.select { |name| node_type?(name) }.to_set
      errors = [] of Error
      root = DefReader.new(ROOT, json, names, file, errors, id).read
      node_types = names.to_h { |name| {name, DefReader.new(name, defs[name], names, file, errors, id).read} }

      new(root, node_types, id).tap(&.errors.concat(errors))
    end

    def self.empty(id : String) : Schema
      new(
        NodeType.new(ROOT, [] of {String, String}, {} of String => String, {} of String => JSON::Any, id),
        {} of String => NodeType,
        id,
      )
    end

    def define(keyword : String, exact : Bool = false) : NodeType
      node_type(keyword) || NodeType.new(
        exact ? keyword : Naming.pascal(keyword),
        [] of {String, String},
        {} of String => String,
        {} of String => JSON::Any,
        id,
        exact: exact,
      ).tap do |node_type|
        @node_types[node_type.name] = node_type
      end
    end

    def declared?(keyword : String?, name : String) : Bool
      node_type = keyword ? node_type(keyword) : root

      !node_type.try(&.field(name)).nil?
    end

    def declare(keyword : String?, declared : AttributeDeclaration) : Nil
      node_type = keyword ? define(keyword) : root
      name, node, items, ref, default = declared.name, declared.node, declared.items, declared.ref, declared.default
      field = declared.exact ? node_type.field(name) || name : node_type.field_key(name)
      children = node_type.children
      children = children.reject(&.[0].==(field)) + [{field, node}] if declared.list && node
      # The latest declaration decides whether it's required.
      required = node_type.required.reject(field)
      declared.required_at.try { |at| required = required.merge({field => at.as(Position | String)}) }
      updated = node_type.copy_with(
        fields: node_type.fields | [field],
        types: node_type.types.merge({field => declared.types}),
        required: required,
        defaults: default ? node_type.defaults.merge({field => default}) : node_type.defaults,
        marks: declared.mark ? node_type.marks | [field] : node_type.marks - [field],
        children: children,
        nodes: node && !declared.list ? node_type.nodes.merge({field => node}) : node_type.nodes,
        items: items ? node_type.items.merge({field => items}) : node_type.items.reject(field),
        references: ref ? node_type.references.merge({field => ref}) : node_type.references.reject(field),
        hashes: declared.hash ? node_type.hashes | [field] : node_type.hashes - [field],
      )
      keyword ? (@node_types[updated.name] = updated) : (@root = updated)
    end

    def node_type(keyword : String) : NodeType?
      node_types.each_value.find { |node_type| node_type.keyword == keyword }
    end

    def keywords : Array(String)
      node_types.each_value.map(&.keyword).to_a
    end

    def id?(name : String) : Bool
      Naming.same?(name, id)
    end

    def node_types_for(named : NodeType?) : Array(NodeType)
      named ? [named] : node_types.values
    end

    def attribute_names : Array(String)
      node_types.values.flat_map(&.attribute_names).uniq
    end

    # The node type of the child nodes `node_type`'s `field` holds.
    def held(node_type : NodeType, field : String) : NodeType?
      node_type.held(field).try { |name| node_types[name]? }
    end

    # The names a selector or `attr()` reads on `node_type`'s nodes: its
    # attributes, and its parents' node types, the shadow attributes.
    def readable_names(node_type : NodeType) : Array(String)
      node_type.attribute_names + parents(node_type).map(&.keyword)
    end

    # Whether a selector or `attr()` reads `name` on `node_type`'s nodes: an
    # attribute, its parent, or, with `id`, its ID.
    def readable?(node_type : NodeType, name : String, id : Bool) : Bool
      !node_type.field(name).nil? || !parent(node_type, name).nil? || (id && node_type.id?(name))
    end

    def parents(node_type : NodeType) : Array(NodeType)
      node_types.values.select do |owner|
        owner.fields.any? { |field| owner.held(field) == node_type.name }
      end
    end

    # The parent's node type named `name`: a shadow attribute, unless
    # `node_type` declares that name.
    def parent(node_type : NodeType, name : String) : NodeType?
      return nil if node_type.field(name)

      parents(node_type).find { |owner| Naming.same?(owner.keyword, name) }
    end

    # Every `$def` is a node type, but the language's own, named with a `$`.
    private def self.node_type?(name : String) : Bool
      !name.starts_with?('$')
    end

    # Every `$def`, one nested in another's `$defs` named after both,
    # `DataTable--Column`, as a `$ref` to it reads.
    private def self.defs(json : JSON::Any, outer : String? = nil) : Hash(String, JSON::Any)
      found = {} of String => JSON::Any
      json[DEFS]?.try(&.as_h?).try &.each do |name, nested|
        full = outer ? "#{outer}#{NESTED}#{name}" : name
        found[full] = nested
        found.merge!(defs(nested, full))
      end

      found
    end

    private def self.external(json : JSON::Any) : String?
      if object = json.as_h?
        ref = object[REF]?.try(&.as_s?)
        return ref if ref && !ref.starts_with?(LOCAL)

        object.each_value { |value| external(value).try { |found| return found } }
      elsif array = json.as_a?
        array.each { |value| external(value).try { |found| return found } }
      end

      nil
    end
  end
end
