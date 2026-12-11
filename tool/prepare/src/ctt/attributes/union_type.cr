require "./data_type"

module Ctt::Attributes
  struct UnionType < DataType
    NAME = Schemas::Schema::TYPE_UNION

    getter value_types : Array(DataType)
    getter node_types : Array(String)
    getter marks : Array(DataType)
    getter kind : UnionKind

    def initialize(
      @value_types : Array(DataType),
      @node_types : Array(String) = [] of String,
      @marks : Array(DataType) = [] of DataType,
    )
      @kind = UnionKind.of(@value_types, @node_types, @marks)
    end

    def_equals_and_hash @value_types, @node_types, @marks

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

    def text? : Bool
      value_types.any?(&.text?)
    end

    def shown : String
      Ctt::Wording.listed(value_types.map(&.shown_taken) + shown_nodes, "or")
    end

    def shown_listed : String
      Ctt::Wording.listed(value_types.map(&.shown_listed) + shown_nodes, "or")
    end

    private def shown_nodes : Array(String)
      node_types.map(&.naming.kebab.wording.article)
    end

    def shown_refused(value : Trees::Value?) : String?
      DataType.shown_refused(value_types, value)
    end
  end
end
