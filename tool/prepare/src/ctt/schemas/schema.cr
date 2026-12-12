module Ctt::Schemas
  class Schema
    TYPE_NULL = "null"
    TYPE_ID   = TYPE_STRING
    TYPE_LIST = "array"
    TYPE_HASH = "object"

    NAME_NESTED = "--"
    TREE_TYPE   = "$type"
    REF_TYPE    = "string"

    def self.empty(id : String) : Schema
      new(
        NodeType.new(ROOT_NAME, id),
        {} of String => NodeType,
        id,
      )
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
      key : String? = nil,
    ) : NodeType
      name = key || (exact ? keyword : keyword.naming.pascal)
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

    def held?(attribute : Attributes::Attribute) : Bool
      !node_types(attribute).empty?
    end

    def keyless?(attribute : Attributes::Attribute) : Bool
      node_types(attribute).none?(&.id_attribute_key)
    end

    def held_items(attribute : Attributes::Attribute, value : Trees::Value) : Array(HeldItem)
      return [HeldItem.new(value, held_type(attribute, value), nil, nil)] if attribute.collection.single?

      if attribute.collection.hash?
        entries = value.as_h? || return [] of HeldItem

        return entries.each_with_index.map do |(key, entry), index|
          HeldItem.new(entry, held_type(attribute, entry), key, index)
        end.to_a
      end

      (value.as_a? || [] of Trees::Value).map_with_index do |item, index|
        HeldItem.new(item, held_type(attribute, item), nil, index)
      end
    end

    def held_type(attribute : Attributes::Attribute, value : Trees::Value) : NodeType?
      value.as_h? || return nil
      children = node_types(attribute)
      return children.first? unless attribute.union

      type = written_type(value) || return nil

      children.find { |child| child.name.naming.pascal == type }
    end

    def written_type(value : Trees::Value) : String?
      value.as_h?.try(&.[TREE_TYPE]?).try(&.as_s?)
    end

    def pointed(attribute : Attributes::Attribute) : Array(NodeType)
      return [] of NodeType unless attribute.attribute_type.ref?

      attribute.node_types.compact_map { |name| node_types[name]? }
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
