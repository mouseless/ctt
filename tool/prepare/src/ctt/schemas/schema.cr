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
      new(NodeType.new(ROOT_NAME, id), id)
    end

    @role_ids = {} of String => Array(Int32)
    @names = {} of String => String
    @held = ({} of Attributes::Attribute => Array(NodeType)).compare_by_identity
    @parents = {} of String => Array(NodeType)

    getter root : NodeType
    getter node_types = {} of String => NodeType
    getter families = {} of String => Array(String)
    getter errors = [] of Error

    getter id : String
    getter declared_root : NodeType { root }
    getter declared_types : Array(NodeType) { node_types.values }

    def initialize(@root : NodeType, @id : String)
    end

    def hold_declared : Nil
      @declared_root = root
      @declared_types = node_types.values
    end

    def define(
      keyword : String,
      exact : Bool = false,
      key : String? = nil,
    ) : NodeType
      name = key || (exact ? keyword : keyword.naming.pascal)
      node_type(keyword) || NodeType.new(name, id, exact: exact).tap do |node_type|
        @held.clear
        @parents.clear
        @node_types[node_type.name] = node_type
        @names[node_type.keyword] ||= node_type.name
      end
    end

    def define_family(keyword : String, members : Array(String)) : Nil
      @families[keyword] = (@families[keyword]? || [] of String) + members
    end

    def family?(keyword : String) : Bool
      @families.has_key?(keyword)
    end

    def family_member(keyword : String) : Attributes::FamilyMember
      Attributes::FamilyMember.new(keyword, members(keyword).map { |node_type| node_member(node_type) })
    end

    def node_member(node_type : NodeType) : Attributes::NodeMember
      Attributes::NodeMember.new(node_type.name, node_type.keyword)
    end

    def every_node_member : Attributes::EveryNodeMember
      Attributes::EveryNodeMember.new(node_types.keys)
    end

    def node_type_named(name : String) : NodeType?
      node_types[name]? || (root if root.name == name)
    end

    def join_families : Nil
      @families.each_key do |family|
        members(family).each { |node_type| node_type.family_ids << family.naming.id }
      end
    end

    def members(family : String, seen : Set(String) = Set(String).new) : Array(NodeType)
      return [] of NodeType unless seen.add?(family)

      @families[family].flat_map do |member|
        family?(member) ? members(member, seen) : node_type(member).try { |held| [held] } || [] of NodeType
      end.uniq
    end

    def attribute_key(keyword : String?, name : String, exact : Bool) : String
      node_type = keyword ? define(keyword) : root

      exact ? name : node_type.value_key(name)
    end

    def declare(keyword : String?, attribute : Attributes::Attribute) : Nil
      node_type = keyword ? define(keyword) : root
      updated = node_type.copy_with(attributes: node_type.attributes.merge({attribute.key => attribute}))
      @role_ids.clear
      @held.clear
      @parents.clear
      keyword ? (@node_types[updated.name] = updated) : (@root = updated)
    end

    def role_ids(role : String) : Array(Int32)
      @role_ids[role] ||= node_types_and_root.flat_map do |node_type|
        node_type.attributes.each_value.select { |held| held.relation.try(&.role) == role }.map(&.key.naming.id).to_a
      end.uniq!
    end

    def node_type(keyword : String) : NodeType?
      @names[keyword]?.try { |name| node_types[name]? }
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

    def held_types(attribute : Attributes::Attribute) : Array(NodeType)
      @held[attribute] ||= node_types(attribute)
    end

    def held?(attribute : Attributes::Attribute) : Bool
      !held_types(attribute).empty?
    end

    def held_items(attribute : Attributes::Attribute, value : Trees::Value) : Array(HeldItem)
      items = [] of HeldItem
      each_held(attribute, value) { |item| items << item }

      items
    end

    def each_held(attribute : Attributes::Attribute, value : Trees::Value, & : HeldItem ->) : Nil
      children = held_types(attribute)
      if attribute.collection.single?
        yield HeldItem.new(value, held_type(attribute, value, children), nil, nil)
      elsif attribute.collection.hash?
        value.as_h?.try &.each_with_index do |(key, entry), index|
          yield HeldItem.new(entry, held_type(attribute, entry, children), key, index)
        end
      else
        value.as_a?.try &.each_with_index do |item, index|
          yield HeldItem.new(item, held_type(attribute, item, children), nil, index)
        end
      end
    end

    def held_type(attribute : Attributes::Attribute, value : Trees::Value) : NodeType?
      held_type(attribute, value, held_types(attribute))
    end

    private def held_type(
      attribute : Attributes::Attribute, value : Trees::Value, children : Array(NodeType),
    ) : NodeType?
      value.as_h? || return nil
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
      @parents[node_type.name] ||= node_types_and_root.select do |owner|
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
