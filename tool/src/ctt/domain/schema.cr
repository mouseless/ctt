module Ctt::Domain
  # The tree's shape, read from a JSON Schema: only `$defs`, local `$ref`s,
  # `default`, `type`, `$Mark` and `$Ref` with its `$type` mean anything
  # here.
  class Schema
    DEFS       = "$defs"
    REF        = "$ref"
    LOCAL      = "#/$defs/"
    PROPERTIES = "properties"
    ITEMS      = "items"
    DEFAULT    = "default"
    REQUIRED   = "required"
    TYPE       = "type"
    ENUM       = "enum"
    ANY_OF     = "anyOf"
    ANY_KEY    = "additionalProperties"
    ROOT       = "(root)"
    # The root as messages name it.
    ROOT_SHOWN = ":root"

    OPTIONAL = "null"
    # The only type an ID takes.
    ID_TYPE   = "string"
    LIST_TYPE = "array"
    HASH_TYPE = "object"

    # The language's own mark type, as a property refers to it.
    MARK = "#/$defs/$Mark"
    # What `$Mark` alone holds: it's `mark(true)`.
    MARK_TYPE = "boolean"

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

    # `file` is where the JSON came from, for errors.
    def self.from_json(json : JSON::Any, file : String, id : String) : Schema
      external(json).try { |ref| raise ExternalRefError.new(file, ref) }

      defs = json[DEFS]?.try(&.as_h?) || {} of String => JSON::Any
      names = defs.keys.select { |name| node_type?(name) }.to_set
      errors = [] of Error
      root = node_type(ROOT, json, names, file, errors, id)
      node_types = names.to_h { |name| {name, node_type(name, defs[name], names, file, errors, id)} }

      new(root, node_types, id).tap(&.errors.concat(errors))
    end

    def self.empty(id : String) : Schema
      new(
        NodeType.new(ROOT, [] of {String, String}, {} of String => String, {} of String => JSON::Any, id),
        {} of String => NodeType,
        id,
      )
    end

    def define(keyword : String) : NodeType
      node_type(keyword) || NodeType.new(
        Naming.pascal(keyword),
        [] of {String, String},
        {} of String => String,
        {} of String => JSON::Any,
        id,
      ).tap do |node_type|
        @node_types[node_type.name] = node_type
      end
    end

    # `required_at` is where a required one is declared, and `default` fills a
    # node lacking it. `node` names the node type of a child node, one or, with
    # `list`, a list of them; `hash` makes a collection a hash.
    def declare(
      keyword : String?,
      name : String,
      types : Array(String),
      required_at : Position?,
      default : JSON::Any? = nil,
      mark : Bool = false,
      node : String? = nil,
      list : Bool = false,
      items : Array(String)? = nil,
      ref : String? = nil,
      hash : Bool = false,
    ) : Nil
      node_type = keyword ? define(keyword) : root
      field = node_type.field(name) || Naming.camel(name)
      children = list && node ? node_type.children.reject(&.[0].==(field)) + [{field, node}] : node_type.children
      nodes = node && !list ? node_type.nodes.merge({field => node}) : node_type.nodes
      # The latest declaration decides whether it's required.
      required = node_type.required.reject(field)
      required_at.try { |at| required = required.merge({field => at.as(Position | String)}) }
      defaults = default ? node_type.defaults.merge({field => default}) : node_type.defaults
      marks = mark ? node_type.marks | [field] : node_type.marks - [field]
      declared = node_type.copy_with(
        fields: node_type.fields | [field],
        types: node_type.types.merge({field => types}),
        required: required,
        defaults: defaults,
        marks: marks,
        children: children,
        nodes: nodes,
        items: items ? node_type.items.merge({field => items}) : node_type.items.reject(field),
        references: ref ? node_type.references.merge({field => ref}) : node_type.references.reject(field),
        hashes: hash ? node_type.hashes | [field] : node_type.hashes - [field],
      )
      keyword ? (@node_types[declared.name] = declared) : (@root = declared)
    end

    def node_type(keyword : String) : NodeType?
      node_types.each_value.find { |node_type| node_type.keyword == keyword }
    end

    def keywords : Array(String)
      node_types.each_value.map(&.keyword).to_a
    end

    # Every `$def` is a node type, but the language's own, named with a `$`.
    private def self.node_type?(name : String) : Bool
      !name.starts_with?('$')
    end

    private def self.node_type(
      name : String,
      schema : JSON::Any,
      names : Set(String),
      file : String,
      errors : Array(Error),
      id : String,
    ) : NodeType
      children = [] of {String, String}
      nodes = {} of String => String
      references = {} of String => String
      defaults = {} of String => JSON::Any
      types = {} of String => Array(String)
      items = {} of String => Array(String)
      hashes = [] of String
      marks = [] of String
      properties(schema).each do |field, property|
        property[DEFAULT]?.try { |value| defaults[field] = value }
        property[TYPE]?.try { |type| types[field] = type.as_a?.try(&.compact_map(&.as_s?)) || [type.as_s? || next] }
        mark(field, property, types, defaults, marks, file, errors)
        unbuilt(field, property).try { |type| errors << UnbuiltTypeError.new(file, type) }
        reference(field, property, names, types, items, references, file, errors)

        target = entry(property).try { |item| reference(item) }
        children << {field, target} if target && names.includes?(target)
        entry(property)
          .try { |item| item[TYPE]? }
          .try { |type| items[field] = type.as_a?.try(&.compact_map(&.as_s?)) || [type.as_s? || next] }
        # A collection's default is always empty, of values or of child
        # nodes: `[]`, or `{}` for a hash of values, while a hash of child
        # nodes is a list until it's exported.
        defaults[field] = JSON::Any.new([] of JSON::Any) if items.has_key?(field) || target
        hashes << field if hash_entry(property)
        defaults[field] = JSON::Any.new({} of String => JSON::Any) if hash_entry(property) && !target
        reference(property).try { |single| nodes[field] = single if names.includes?(single) }
      end

      listed = schema[REQUIRED]?.try(&.as_a?) || [] of JSON::Any
      # A `null` among a property's types makes it optional, as `?` does.
      fields = listed.compact_map(&.as_s?).reject { |field| types[field]?.try(&.includes?(OPTIONAL)) }
      required = fields.to_h { |field| {field, file.as(Position | String)} }

      id_field = types.keys.find { |field| Naming.key(field) == Naming.key(id) }
      if id_field && (types[id_field] - [OPTIONAL, ID_TYPE]).any?
        errors << IdTypeError.new(file, name == ROOT ? ROOT_SHOWN : Naming.kebab(name), id)
      end

      NodeType.new(
        name, children, references, defaults, id, properties(schema).keys, types, required,
        marks: marks, nodes: nodes, items: items, hashes: hashes,
      )
    end

    # What a collection holds: a list's `items`, or a hash's
    # `additionalProperties`, `{ "type": "object", "additionalProperties":
    # { "type": "string" } }`.
    private def self.entry(property : JSON::Any) : JSON::Any?
      property[ITEMS]? || hash_entry(property)
    end

    private def self.hash_entry(property : JSON::Any) : JSON::Any?
      return nil unless property[TYPE]?.try(&.as_s?) == HASH_TYPE

      property[ANY_KEY]?.try { |entry| entry if entry.as_h? }
    end

    # `{ "$ref": "#/$defs/$Mark" }`: a mark, `mark(true)` without a type or
    # a default, and with a default alone the default's type, as a block's
    # literal; an array of them, a list of marks, which takes a type and no
    # default.
    private def self.mark(
      field : String,
      property : JSON::Any,
      types : Hash(String, Array(String)),
      defaults : Hash(String, JSON::Any),
      marks : Array(String),
      file : String,
      errors : Array(Error),
    ) : Nil
      if property[REF]?.try(&.as_s?) == MARK
        marks << field
        return if property[TYPE]?

        if default = property[DEFAULT]?
          literal_type(default).try { |type| types[field] = [type] }
          return
        end

        types[field] = [MARK_TYPE]
        defaults[field] = JSON::Any.new(true)
      end

      item = entry(property) || return
      return unless item[REF]?.try(&.as_s?) == MARK

      marks << field
      return unless item[DEFAULT]? || !item[TYPE]?

      errors << UntypedMarksError.new(file, Naming.kebab(field), hash_entry(property) ? "hash" : "list")
    end

    # `{ "$ref": "#/$defs/$Ref", "$type": "Class" }`: a ref to a node of a
    # type the schema has, holding its ref ID, a string; as `items`, a list
    # of them, and never a hash, as a list is keyed by ref ID already.
    private def self.reference(
      field : String,
      property : JSON::Any,
      names : Set(String),
      types : Hash(String, Array(String)),
      items : Hash(String, Array(String)),
      references : Hash(String, String),
      file : String,
      errors : Array(Error),
    ) : Nil
      if hash_entry(property).try { |entry| ref?(entry) }
        return errors << RefHashError.new(file, Naming.kebab(field))
      end

      item = property[ITEMS]?
      ref = ref?(property) ? property : (item if item && ref?(item))
      return unless ref

      node_type = ref[REF_NODE_TYPE]?.try(&.as_s?) || ""
      unless names.includes?(node_type)
        errors << UnknownRefNodeTypeError.new(file, Naming.kebab(node_type), names.map { |name| Naming.kebab(name) })
        return
      end

      references[field] = node_type
      ref == property ? (types[field] ||= [REF_TYPE]) : (items[field] ||= [REF_TYPE])
    end

    private def self.ref?(schema : JSON::Any) : Bool
      schema[REF]?.try(&.as_s?) == REF_DEF
    end

    private def self.literal_type(value : JSON::Any) : String?
      case value.raw
      when Bool       then MARK_TYPE
      when String     then "string"
      when Int, Float then "number"
      end
    end

    # What a property declares that isn't built yet: a `$` type but `$Mark`
    # and `$Ref`, `json` written as `{}`, an enum, a union, or `any` as a
    # name.
    private def self.unbuilt(field : String, property : JSON::Any) : String?
      own = reference(property) || entry(property).try { |item| reference(item) }
      return own if own && own.starts_with?('$') && ![MARK, REF_DEF].includes?("#{LOCAL}#{own}")

      name = Naming.kebab(field)
      return "#{name}: {}" if property.as_h?.try(&.empty?)
      return "#{name}: #{ENUM}" if property[ENUM]?
      return "#{name}: #{ANY_OF}" if property[ANY_OF]?
      return "#{name}: #{ANY_KEY}" if property[ANY_KEY]? && !hash_entry(property)

      types = property[TYPE]?.try(&.as_a?).try { |list| list.compact_map(&.as_s?) - [OPTIONAL] }
      "#{name}: #{types.join(" | ")}" if types && types.size > 1
    end

    private def self.properties(schema : JSON::Any) : Hash(String, JSON::Any)
      schema[PROPERTIES]?.try(&.as_h?) || {} of String => JSON::Any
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

    # Every `$ref` is local by now.
    private def self.reference(schema : JSON::Any) : String?
      ref = schema[REF]?.try(&.as_s?)
      return nil unless ref

      ref.lchop(LOCAL)
    end
  end
end
