module Ctt::Attributes
  abstract struct UnionMember
    def value_type : DataType?
    end

    def mark : DataType?
    end

    def node_types : Array(String)
      [] of String
    end

    def covers?(other : UnionMember) : Bool
      false
    end

    def block_written(keyword : String) : String?
    end

    def refused_name(position : Position, name : String, keywords : Array(String)) : ::Ctt::Error?
    end

    def refused_empty(position : Position, attribute : String) : ::Ctt::Error?
    end

    abstract def twice(position : Position, attribute : String, written : String) : ::Ctt::Error
    abstract def shown_taken : String

    def shown_listed : String
      shown_taken
    end
  end

  abstract struct TypedMember < UnionMember
    def initialize(@type : DataType)
    end

    def value_type : DataType?
      @type
    end

    def covers?(other : UnionMember) : Bool
      held = other.value_type || return false

      @type.is_a?(EnumType) ? held.is_a?(EnumType) : held == @type
    end

    def twice(position : Position, attribute : String, written : String) : ::Ctt::Error
      return Schemas::UnionEnumTwiceError.new(position, attribute, written) if @type.is_a?(EnumType)

      Schemas::UnionTwiceError.new(position, attribute, @type.name)
    end

    def shown_taken : String
      @type.shown_taken
    end

    def shown_listed : String
      @type.shown_listed
    end
  end

  struct ValueMember < TypedMember
  end

  struct MarkMember < TypedMember
    def mark : DataType?
      @type
    end
  end

  struct NodeMember < UnionMember
    def initialize(@name : String, @keyword : String)
    end

    def node_types : Array(String)
      [@name]
    end

    def covers?(other : UnionMember) : Bool
      other.is_a?(NodeMember) && other.node_types == node_types
    end

    def block_written(keyword : String) : String?
      "#{keyword} { ... }"
    end

    def twice(position : Position, attribute : String, written : String) : ::Ctt::Error
      Schemas::UnionTwiceError.new(position, attribute, @keyword)
    end

    def shown_taken : String
      @name.naming.kebab.wording.article
    end
  end

  struct EveryNodeMember < UnionMember
    SHOWN = "a node"

    def initialize(@names : Array(String))
    end

    def node_types : Array(String)
      @names
    end

    def covers?(other : UnionMember) : Bool
      !other.node_types.empty?
    end

    def block_written(keyword : String) : String?
      "its type, as #{keyword} { ... }"
    end

    def refused_name(position : Position, name : String, keywords : Array(String)) : ::Ctt::Error?
      Schemas::UnknownNodeTypeError.new(position, name, keywords)
    end

    def refused_empty(position : Position, attribute : String) : ::Ctt::Error?
      NoEmptyValueError.new(position, attribute, SHOWN)
    end

    def twice(position : Position, attribute : String, written : String) : ::Ctt::Error
      Schemas::UnionTwiceError.new(position, attribute, Schemas::UnionMembers::NODE)
    end

    def shown_taken : String
      SHOWN
    end
  end
end
