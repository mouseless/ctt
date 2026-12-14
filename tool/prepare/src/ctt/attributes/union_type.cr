require "./data_type"

module Ctt::Attributes
  struct UnionType < DataType
    NAME     = Schemas::Schema::TYPE_UNION
    ANY      = "any value"
    ANY_MANY = "any values"

    getter members : Array(UnionMember)
    getter value_types : Array(DataType)
    getter node_types : Array(String)
    getter marks : Array(DataType)
    getter kind : UnionKind
    getter? any : Bool

    def self.any : UnionType
      members = Schemas::Schema::TYPE_ANY_OF.map do |name|
        ValueMember.new(DataType.named(name).not_nil!).as(UnionMember)
      end

      new(members, any: true)
    end

    def initialize(@members : Array(UnionMember), @any : Bool = false)
      @value_types = @members.compact_map(&.value_type)
      @node_types = @members.flat_map(&.node_types)
      @marks = @members.compact_map(&.mark)
      @kind = UnionKind.of(@value_types, @node_types, @marks)
    end

    def_equals_and_hash @members, @any

    def block_written(keyword : String) : String?
      members.compact_map(&.block_written(keyword)).first?
    end

    def refused_name(position : Position, name : String, keywords : Array(String)) : ::Ctt::Error?
      members.compact_map(&.refused_name(position, name, keywords)).first?
    end

    def refused_empty(position : Position, attribute : String) : ::Ctt::Error?
      members.compact_map(&.refused_empty(position, attribute)).first?
    end

    def nodes_members : Array(NodesMember)
      members.compact_map(&.as?(NodesMember))
    end

    def marks_only? : Bool
      node_types.empty? && !marks.empty? && marks.size == value_types.size
    end

    def keyed_type(schema : Schemas::Schema) : Schemas::NodeType?
      node_types.compact_map { |name| schema.node_types[name]? }.find(&.id_attribute_key)
    end

    def marks_or_values? : Bool
      !marks.empty? && value_types.any? { |type| !marks.includes?(type) }
    end

    def marks_take?(types : Array(DataType)) : Bool
      !types.empty? && types.all? { |type| marks.includes?(type) || type.is_a?(IntegerType) && marks.any?(NumberType) }
    end

    def name : String
      NAME
    end

    def takes?(value : Trees::Value?) : Bool
      DataType.takes?(value_types, value)
    end

    def empty : Trees::Value?
      nil
    end

    def numeric? : Bool
      value_types.any?(&.numeric?)
    end

    def takes_json? : Bool
      value_types.any?(&.takes_json?)
    end

    def text? : Bool
      value_types.any?(&.text?)
    end

    def shown : String
      return ANY if any?

      Ctt::Wording.listed(members.map(&.shown_taken), "or")
    end

    def shown_listed : String
      return ANY if any?

      Ctt::Wording.listed(members.map(&.shown_listed), "or")
    end

    def shown_plural : String
      any? ? ANY_MANY : super
    end

    def shown_refused(value : Trees::Value?) : String?
      DataType.shown_refused(value_types, value)
    end
  end
end
