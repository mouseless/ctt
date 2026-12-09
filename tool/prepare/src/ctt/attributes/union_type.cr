require "./data_type"

module Ctt::Attributes
  struct UnionType < DataType
    NAME = Schemas::Schema::TYPE_UNION

    getter types : Array(DataType)
    getter kind : UnionKind

    def initialize(@types : Array(DataType))
      @kind = UnionKind.of(@types)
    end

    def name : String
      NAME
    end

    def takes?(value : Trees::Value?) : Bool
      DataType.takes?(types, value)
    end

    def empty : Trees::Value?
      nil
    end

    def numeric? : Bool
      types.any?(&.numeric?)
    end

    def text? : Bool
      types.any?(&.text?)
    end

    def shown : String
      Ctt::Wording.listed(types.map(&.shown_taken), "or")
    end

    def shown_listed : String
      Ctt::Wording.listed(types.map(&.shown_listed), "or")
    end

    def shown_refused(value : Trees::Value?) : String?
      DataType.shown_refused(types, value)
    end
  end
end
