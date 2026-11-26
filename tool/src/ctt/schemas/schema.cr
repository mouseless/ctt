module Ctt::Schemas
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
    REF_NODE      = "ref(node)"
    REF_TYPE      = "string"

    def self.from_json(json : JSON::Any, file : String, id : String, tree : Trees::TreeName) : Schema
      external(json).try { |ref| raise ExternalRefError.new(file, ref) }

      defs = defs(json)
      names = defs.keys.select { |name| node_type?(name) }.to_set
      errors = [] of Error
      root = DefReader.new(ROOT_NAME, json, names, file, errors, id, tree).read
      node_types = names.to_h { |name| {name, DefReader.new(name, defs[name], names, file, errors, id, tree).read} }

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

    def declare(keyword : String?, declared : Attributes::AttributeDeclaration) : Nil
      node_type = keyword ? define(keyword) : root
      name = declared.name
      attribute_key = declared.exact ? node_type.attribute_key(name) || name : node_type.json_key(name)
      attribute = Attributes::Attribute.new(
        attribute_key,
        attribute_type: attribute_type(declared),
        collection: collection(declared),
        node_type: declared.ref || declared.node,
        data_type: Attributes::DataType.first(declared.items || declared.types),
        optional: declared.types.includes?(TYPE_NULL),
        default: declared.default,
        required: declared.required_at,
      )
      updated = node_type.copy_with(attributes: node_type.attributes.merge({attribute_key => attribute}))
      keyword ? (@node_types[updated.name] = updated) : (@root = updated)
    end

    def node_type(keyword : String) : NodeType?
      node_types.each_value.find { |node_type| node_type.keyword == keyword }
    end

    def keywords : Array(String)
      node_types.each_value.map(&.keyword).to_a
    end

    def id?(name : String) : Bool
      name.naming.same?(id)
    end

    def node_types_for(named : NodeType?) : Array(NodeType)
      named ? [named] : node_types.values
    end

    def attribute_names : Array(String)
      node_types.values.flat_map(&.attribute_names).uniq
    end

    def node_type(attribute : Attributes::Attribute) : NodeType?
      attribute.node_type.try { |name| node_types[name]? }
    end

    private def attribute_type(declared : Attributes::AttributeDeclaration) : Attributes::AttributeType
      return Attributes::AttributeType::Ref if declared.ref
      return Attributes::AttributeType::NodeType if declared.node
      return Attributes::AttributeType::Mark if declared.mark

      Attributes::AttributeType::DataType
    end

    private def collection(declared : Attributes::AttributeDeclaration) : Attributes::Collection
      return Attributes::Collection::Hash if declared.hash
      return Attributes::Collection::List if declared.items || (declared.node && declared.list)

      Attributes::Collection::Single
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
          attribute.attribute_type.node_type? && attribute.node_type == node_type.name
        end
      end
    end

    def parent(node_type : NodeType, name : String) : NodeType?
      return nil if node_type.attribute_key(name)

      parents(node_type).find { |owner| owner.keyword.naming.same?(name) || owner.named_inline?(name) }
    end
  end
end
