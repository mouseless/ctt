require "./data_type"

module Ctt::Attributes
  struct UnionType < DataType
    NAME = Schemas::Schema::TYPE_UNION

    getter value_types : Array(DataType)
    getter node_types : Array(String)
    getter kind : UnionKind

    def initialize(@value_types : Array(DataType), @node_types : Array(String) = [] of String)
      @kind = UnionKind.of(@value_types, @node_types)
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
