module Ctt::Schemas
  class Schema
    TYPE_NULL = "null"
    TYPE_ID   = TYPE_STRING
    TYPE_LIST = "array"
    TYPE_HASH = "object"

    MARK_DEF = "#/$defs/$Mark"
    NODE_DEF = "#/$defs/$Node"
    ANY_DEF  = "#/$defs/$Any"

    KEY_DEFS       = "$defs"
    KEY_REF        = "$ref"
    KEY_PROPERTIES = "properties"
    KEY_ITEMS      = "items"
    KEY_DEFAULT    = "default"
    KEY_REQUIRED   = "required"
    KEY_TYPE       = "type"
    KEY_ENUM       = "enum"
    KEY_ANY_OF     = "anyOf"
    KEY_CONST      = "const"
    KEY_ONE_OF     = "oneOf"
    KEY_ANY_KEY    = "additionalProperties"

    NAME_NESTED   = "--"
    REF_LOCAL     = "#/$defs/"
    REF_DEF       = "#/$defs/$Ref"
    REF_NODE_TYPE = "$type"
    TREE_TYPE     = "$type"
    REF_NODE      = "ref(node)"
    REF_TYPE      = "string"
    REL_DEF       = "#/$defs/$Rel"
    REL_ROLE      = "$role"
    REL_OPPOSITE  = "$opposite"
    REL_NODE      = "rel(node)"

    def self.from_json(json : JSON::Any, file : String, id : String, tree : Trees::TreeName) : Schema
      errors = [] of Error
      return empty(id).tap(&.errors.<<(SchemaRootError.new(file))) unless json.as_h?

      external(json).try { |ref| errors << UnbuiltRefError.new(file, ref) }
      defs = defs(json)
      names = defs.keys.select { |name| node_type?(name) }.to_set
      families = names.select { |name| defs[name][KEY_ONE_OF]? }.to_set
      root = DefReader.new(ROOT_NAME, json, names, families, file, errors, id, tree).read
      node_types = names.to_h do |name|
        {name, DefReader.new(name, defs[name], names, families, file, errors, id, tree).read}
      end

      new(root, node_types, id).tap(&.errors.concat(errors))
    end

    def self.empty(id : String) : Schema
      new(
        NodeType.new(ROOT_NAME, id),
        {} of String => NodeType,
        id,
      )
    end

    private def self.node_type?(name : String) : Bool
      !name.starts_with?('$')
    end

    private def self.defs(
      json : JSON::Any,
      outer : String? = nil,
    ) : Hash(String, JSON::Any)
      found = {} of String => JSON::Any
      json[KEY_DEFS]?.try(&.as_h?).try &.each do |name, nested|
        next unless nested.as_h?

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

    getter root : NodeType
    getter node_types : Hash(String, NodeType)
    getter errors = [] of Error

    getter id : String

    def initialize(@root : NodeType, @node_types : Hash(String, NodeType), @id : String)
    end

    def define(
      keyword : String,
      exact : Bool = false,
    ) : NodeType
      name = exact ? keyword : keyword.naming.pascal
      node_type(keyword) || NodeType.new(name, id, exact: exact).tap do |node_type|
        @node_types[node_type.name] = node_type
      end
    end

    def declared?(keyword : String?, name : String) : Bool
      node_type = keyword ? node_type(keyword) : root

      !node_type.try(&.attribute_key(name)).nil?
    end

    def attribute_key(keyword : String?, name : String, exact : Bool) : String
      node_type = keyword ? define(keyword) : root

      exact ? name : node_type.value_key(name)
    end

    def declare(keyword : String?, attribute : Attributes::Attribute) : Nil
      node_type = keyword ? define(keyword) : root
      updated = node_type.copy_with(attributes: node_type.attributes.merge({attribute.key => attribute}))
      keyword ? (@node_types[updated.name] = updated) : (@root = updated)
    end

    def node_type(keyword : String) : NodeType?
      node_types.each_value.find { |node_type| node_type.keyword == keyword }
    end

    def node_type_or_value(
      name : String, position : Position,
      exact : Bool = false,
    ) : NodeType?
      return nil if !exact && TYPE_VALUES.includes?(name)

      node_type(name) || raise UnknownTypeError.new(position, name, TYPE_VALUES + keywords)
    end

    def keywords : Array(String)
      node_types.each_value.map(&.keyword).to_a
    end

    def id?(name : String) : Bool
      name.naming.same?(id)
    end

    def node_types_for(named : NodeType?) : Array(NodeType)
      named ? [named] : node_types_and_root
    end

    def node_types_and_root : Array(NodeType)
      node_types.values << root
    end

    def attribute_names : Array(String)
      node_types.values.flat_map(&.attribute_names).uniq
    end

    def node_types(attribute : Attributes::Attribute) : Array(NodeType)
      return [] of NodeType unless attribute.holds_nodes?

      attribute.node_types.compact_map { |name| node_types[name]? }
    end

    def held_type(attribute : Attributes::Attribute, json : JSON::Any) : NodeType?
      object = json.as_h? || return nil
      children = node_types(attribute)
      return children.first? unless attribute.union

      type = object[TREE_TYPE]?.try(&.as_s?) || return nil

      children.find { |child| child.name.naming.pascal == type }
    end

    def pointed(attribute : Attributes::Attribute) : NodeType?
      attribute.pointed.try { |name| node_types[name]? }
    end

    def readable_names(node_type : NodeType) : Array(String)
      node_type.attribute_names + parents(node_type).map(&.keyword)
    end

    def readable?(node_type : NodeType, name : String, id : Bool) : Bool
      !node_type.attribute_key(name).nil? || !parent(node_type, name).nil? || (id && node_type.id?(name))
    end

    def parents(node_type : NodeType) : Array(NodeType)
      (node_types.values + [root]).select do |owner|
        owner.attributes.each_value.any? do |attribute|
          attribute.holds_nodes? && attribute.node_types.includes?(node_type.name)
        end
      end
    end

    def parent(node_type : NodeType, name : String) : NodeType?
      return nil if node_type.attribute_key(name)

      parents(node_type).find { |owner| owner.keyword.naming.same?(name) || owner.named_inline?(name) }
    end
  end
end
