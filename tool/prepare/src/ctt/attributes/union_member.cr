module Ctt::Attributes
  abstract struct UnionMember
    def value_type : DataType?
    end

    def mark : DataType?
    end

    def node_type : String?
    end

    abstract def shown_taken : String
    abstract def shown_listed : String
  end

  struct ValueMember < UnionMember
    def initialize(@type : DataType, @marked : Bool = false)
    end

    def value_type : DataType?
      @type
    end

    def mark : DataType?
      @type if @marked
    end

    def shown_taken : String
      @type.shown_taken
    end

    def shown_listed : String
      @type.shown_listed
    end
  end

  struct NodeMember < UnionMember
    def initialize(@name : String)
    end

    def node_type : String?
      @name
    end

    def shown_taken : String
      @name.naming.kebab.wording.article
    end

    def shown_listed : String
      shown_taken
    end
  end
end
