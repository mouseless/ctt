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

    abstract def covered_error(position : Position, attribute : String, written : String) : ::Ctt::Error

    def covering_error(
      covered : UnionMember, position : Position, attribute : String,
      written : String, beside : String,
    ) : ::Ctt::Error
      covered.covered_error(position, attribute, written)
    end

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

    def covered_error(position : Position, attribute : String, written : String) : ::Ctt::Error
      return Schemas::UnionCoversEnumError.new(position, attribute, written) if @type.is_a?(EnumType)

      Schemas::UnionCoversError.new(position, attribute, @type.name)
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

  struct AnyMember < TypedMember
    def initialize
      super(UnionType.any)
    end

    def covers?(other : UnionMember) : Bool
      !other.value_type.nil?
    end

    def covered_error(position : Position, attribute : String, written : String) : ::Ctt::Error
      Schemas::UnionCoversError.new(position, attribute, Schemas::UnionMembers::ANY)
    end

    def covering_error(
      covered : UnionMember, position : Position, attribute : String,
      written : String, beside : String,
    ) : ::Ctt::Error
      return super if covered.is_a?(AnyMember)

      Schemas::UnionCoveredError.new(position, attribute, Schemas::UnionMembers::ANY, beside)
    end
  end

  abstract struct NodesMember < UnionMember
    abstract def keyword : String
    abstract def holds?(name : String) : Bool
    abstract def reads?(position : Position, name : String, schema : Schemas::Schema) : Bool
    abstract def unread_error(
      position : Position, name : String, schema : Schemas::Schema, tree : Trees::TreeName?,
    ) : ::Ctt::Error

    def check_read(position : Position, name : String, schema : Schemas::Schema, tree : Trees::TreeName?) : Nil
      raise unread_error(position, name, schema, tree) unless reads?(position, name, schema)
    end
  end

  struct NodeMember < NodesMember
    getter keyword : String

    def initialize(@name : String, @keyword : String)
    end

    def holds?(name : String) : Bool
      name == @name
    end

    def reads?(position : Position, name : String, schema : Schemas::Schema) : Bool
      node_type = schema.node_type_named(@name) || return true
      node_type.check_name(name, position)

      schema.readable?(node_type, name, id: true)
    end

    def unread_error(
      position : Position, name : String, schema : Schemas::Schema, tree : Trees::TreeName?,
    ) : ::Ctt::Error
      names = schema.node_type_named(@name).try { |node_type| schema.readable_names(node_type) } || [] of String

      UnknownAttributeError.new(position, @keyword, name, names)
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

    def covered_error(position : Position, attribute : String, written : String) : ::Ctt::Error
      Schemas::UnionCoversError.new(position, attribute, @keyword)
    end

    def shown_taken : String
      @name.naming.kebab.wording.article
    end
  end

  struct FamilyMember < NodesMember
    getter keyword : String
    getter node_types : Array(String)

    @held : Set(String)

    def initialize(@keyword : String, @members : Array(NodeMember))
      @node_types = @members.flat_map(&.node_types)
      @held = @node_types.to_set
    end

    def holds?(name : String) : Bool
      @held.includes?(name)
    end

    def reads?(position : Position, name : String, schema : Schemas::Schema) : Bool
      member_types(schema).any? { |member| schema.readable?(member, name, id: true) }
    end

    def unread_error(
      position : Position, name : String, schema : Schemas::Schema, tree : Trees::TreeName?,
    ) : ::Ctt::Error
      names = member_types(schema).flat_map { |member| schema.readable_names(member) }.uniq

      Selectors::NoMemberAttributeError.new(position, @keyword, name, names)
    end

    private def member_types(schema : Schemas::Schema) : Array(Schemas::NodeType)
      @node_types.compact_map { |member| schema.node_types[member]? }
    end

    def covers?(other : UnionMember) : Bool
      !shared(other).nil? && !held_within?(other)
    end

    def block_written(keyword : String) : String?
      "a member, as #{keyword} { ... }"
    end

    def refused_name(position : Position, name : String, keywords : Array(String)) : ::Ctt::Error?
      Schemas::FamilyNamedError.new(position, name) if name == @keyword
    end

    def covering_error(
      covered : UnionMember, position : Position, attribute : String,
      written : String, beside : String,
    ) : ::Ctt::Error
      member = shared(covered) || return super

      Schemas::UnionCoversMemberError.new(position, attribute, member.keyword, @keyword)
    end

    def covered_error(position : Position, attribute : String, written : String) : ::Ctt::Error
      Schemas::UnionCoversError.new(position, attribute, @keyword)
    end

    def shown_taken : String
      @keyword.wording.article
    end

    private def shared(other : UnionMember) : NodeMember?
      held = other.node_types.to_set

      @members.find { |member| member.node_types.any? { |name| held.includes?(name) } }
    end

    private def held_within?(other : UnionMember) : Bool
      held = other.node_types.to_set

      held.size > @held.size && @held.subset_of?(held)
    end
  end

  struct EveryNodeMember < NodesMember
    SHOWN = "a node"

    @held : Set(String)

    def initialize(@names : Array(String))
      @held = @names.to_set
    end

    def keyword : String
      Schemas::UnionMembers::NODE
    end

    def holds?(name : String) : Bool
      @held.includes?(name)
    end

    def reads?(position : Position, name : String, schema : Schemas::Schema) : Bool
      return true if schema.node_type(name) || name == Schemas::Schema::ROOT_NAME

      schema.node_types_and_root.any? { |any| any.attribute_key(name) || any.id?(name) }
    end

    def unread_error(
      position : Position, name : String, schema : Schemas::Schema, tree : Trees::TreeName?,
    ) : ::Ctt::Error
      Selectors::AnyNodeTypeAttributeError.new(position, name, schema.attribute_names, tree)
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

    def covered_error(position : Position, attribute : String, written : String) : ::Ctt::Error
      Schemas::UnionCoversError.new(position, attribute, Schemas::UnionMembers::NODE)
    end

    def shown_taken : String
      SHOWN
    end
  end
end
