module Ctt::Domain
  class Schema
    KEY_DEFS       = "$defs"
    KEY_REF        = "$ref"
    KEY_PROPERTIES = "properties"
    KEY_ITEMS      = "items"
    KEY_DEFAULT    = "default"
    KEY_REQUIRED   = "required"
    KEY_TYPE       = "type"
    KEY_ENUM       = "enum"
    KEY_ANY_OF     = "anyOf"
    KEY_ONE_OF     = "oneOf"
    KEY_ANY_KEY    = "additionalProperties"

    NAME_NESTED = "--"

    ROOT_NAME  = "cttl"
    ROOT_SHOWN = ":root"

    TYPE_NULL       = "null"
    TYPE_INTEGER    = "integer"
    TYPE_NUMBER     = "number"
    TYPE_STRING     = "string"
    TYPE_BOOLEAN    = "boolean"
    TYPE_ID         = "string"
    TYPE_LIST       = "array"
    TYPE_HASH       = "object"
    TYPE_PRIMITIVES = [TYPE_STRING, TYPE_NUMBER, TYPE_INTEGER, TYPE_BOOLEAN]

    MARK_DEF  = "#/$defs/$Mark"
    MARK_TYPE = TYPE_BOOLEAN

    REF_LOCAL     = "#/$defs/"
    REF_DEF       = "#/$defs/$Ref"
    REF_NODE_TYPE = "$type"
    REF_TYPE      = "string"

    getter root : NodeType
    getter node_types : Hash(String, NodeType)
    getter errors = [] of Error

    getter id : String

    def initialize(@root : NodeType, @node_types : Hash(String, NodeType), @id : String)
    end

    def self.primitive_type(value : JSON::Any) : String?
      case raw = value.raw
      when Bool   then TYPE_BOOLEAN
      when Int    then TYPE_INTEGER
      when Float  then raw == raw.trunc ? TYPE_INTEGER : TYPE_NUMBER
      when String then TYPE_STRING
      end
    end

    def self.takes?(types : Array(String), primitive : String) : Bool
      types.includes?(primitive) || (primitive == TYPE_INTEGER && types.includes?(TYPE_NUMBER))
    end

    def self.from_json(json : JSON::Any, file : String, id : String) : Schema
      external(json).try { |ref| raise ExternalRefError.new(file, ref) }

      defs = defs(json)
      names = defs.keys.select { |name| node_type?(name) }.to_set
      errors = [] of Error
      root = DefReader.new(ROOT_NAME, json, names, file, errors, id).read
      node_types = names.to_h { |name| {name, DefReader.new(name, defs[name], names, file, errors, id).read} }

      new(root, node_types, id).tap(&.errors.concat(errors))
    end

    def self.empty(id : String) : Schema
      new(
        NodeType.new(ROOT_NAME, [] of {String, String}, {} of String => String, {} of String => JSON::Any, id),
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
      required = node_type.required.reject(field)
      declared.required_at.try { |at| required = required.merge({field => at.as(Position | String)}) }
      updated = node_type.copy_with(
        fields: node_type.fields | [field],
        types: node_type.types.merge({field => declared.types}),
        required: required,
        defaults: default ? node_type.defaults.merge({field => default}) : node_type.defaults.reject(field),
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

    def held(node_type : NodeType, field : String) : NodeType?
      node_type.held(field).try { |name| node_types[name]? }
    end

    def readable_names(node_type : NodeType) : Array(String)
      node_type.attribute_names + parents(node_type).map(&.keyword)
    end

    def readable?(node_type : NodeType, name : String, id : Bool) : Bool
      !node_type.field(name).nil? || !parent(node_type, name).nil? || (id && node_type.id?(name))
    end

    def parents(node_type : NodeType) : Array(NodeType)
      (node_types.values + [root]).select do |owner|
        owner.fields.any? { |field| owner.held(field) == node_type.name }
      end
    end

    def parent(node_type : NodeType, name : String) : NodeType?
      return nil if node_type.field(name)

      parents(node_type).find { |owner| Naming.same?(owner.keyword, name) || owner.named_inline?(name) }
    end

    private def self.node_type?(name : String) : Bool
      !name.starts_with?('$')
    end

    private def self.defs(json : JSON::Any, outer : String? = nil) : Hash(String, JSON::Any)
      found = {} of String => JSON::Any
      json[KEY_DEFS]?.try(&.as_h?).try &.each do |name, nested|
        full = outer ? "#{outer}#{NAME_NESTED}#{name}" : name
        found[full] = nested
        found.merge!(defs(nested, full))
      end

      found
    end

    private def self.external(json : JSON::Any) : String?
      if object = json.as_h?
        ref = object[KEY_REF]?.try(&.as_s?)
        return ref if ref && !ref.starts_with?(REF_LOCAL)

        object.each_value { |value| external(value).try { |found| return found } }
      elsif array = json.as_a?
        array.each { |value| external(value).try { |found| return found } }
      end

      nil
    end
  end
end
