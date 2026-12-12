module Ctt::Schemas
  class DeclareAttribute
    EMPTY_LIST = Trees::Value.new([] of Trees::Value)
    EMPTY_HASH = Trees::Value.new({} of String => Trees::Value)
    ENTRY      = "a hash entry"

    def initialize(
      @schema : Schemas::Schema,
      @tree : Trees::TreeName,
      @before_file : Bool,
      @keyword : String?,
      @attribute : Syntax::SchemaAttribute,
      @errors : Array(Error) = [] of Error,
    )
    end

    def execute : Nil
      declare(@attribute.type)
    end

    private def declare(type : Syntax::NamedType) : Nil
      if node?(type.name, type.exact) || @schema.family?(type.name)
        return declare(Syntax::UnionType.new([type] of Syntax::UnionMember, type.name, type.position))
      end

      node_type = @schema.node_type_or_value(type.name, type.position, type.exact)
      return declare_value(type.name, nil, type.position) unless node_type

      refuse_id(type.position)

      list = @attribute.list || hash?
      declare_attribute([] of String, list ? EMPTY_LIST : nil, nodes: [node_type.name], list: list)
    end

    private def declare(type : Syntax::LiteralType) : Nil
      declare_value(type.primitive, given(type), type.position)
    end

    private def declare(type : Syntax::DefaultsType) : Nil
      declare_value(type.primitive, collected(type), type.position)
    end

    private def declare(type : Syntax::MarkType) : Nil
      refuse_source_only(type.position, Attributes::AttributeType::Mark)

      names = type.names.try { |listed| enum_names.read(listed) }
      default = type.defaults.try { |defaults| collected(defaults) }
      default ||= type.default.try { |value| given(Syntax::LiteralType.new(type.held, value, type.offset)) }
      declare_value(type.held, default, type.offset, mark: true, data_type: names)
    end

    private def declare(type : Syntax::EnumType) : Nil
      refuse_id(type.position)

      declare_value(Schemas::Schema::TYPE_ENUM, nil, type.position, data_type: enum_names.read(type))
    end

    private def declare(type : Syntax::UnionType) : Nil
      refuse_id(type.position)
      union = UnionMembers.new(@schema, type, @attribute.name, enum_names).read
      marked = !union.marks.empty?
      refuse_source_only(type.position, Attributes::AttributeType::Mark) if marked
      if union.node_types.empty?
        return declare_value(Schemas::Schema::TYPE_UNION, nil, type.position, mark: marked, data_type: union)
      end

      list = @attribute.list || hash?
      declare_attribute(
        [] of String, list ? empty_collection : nil,
        nodes: union.node_types, kind: union.kind.attribute_type, list: list, data_type: union,
      )
    end

    private def node?(name : String, exact : Bool) : Bool
      !exact && name == UnionMembers::NODE
    end

    private def enum_names : EnumNames
      EnumNames.new(@attribute.name, @errors)
    end

    private def declare(type : Syntax::RefType) : Nil
      refuse_source_only(type.position, Attributes::AttributeType::Ref, type.relation)
      @attribute.hash.try { |position| raise Schemas::RefHashError.new(position, @attribute.name, type.relation) }
      refuse_id(type.offset)

      items = [Schemas::Schema::REF_TYPE] if @attribute.list
      types = [items ? Schemas::Schema::TYPE_LIST : Schemas::Schema::REF_TYPE]
      default = EMPTY_LIST if @attribute.list
      declare_attribute(types, default, items: items, pointing: pointing(type), relation: relation(type))
    end

    private def pointing(type : Syntax::RefType) : Attributes::NodesMember
      name = type.node_type
      family = @schema.family?(name)
      if family || node?(name, type.exact)
        type.opposite.try { |opposite| raise OppositeFarError.new(opposite.position, @attribute.name, name) }

        return family ? @schema.family_member(name) : @schema.every_node_member
      end

      node_type = @schema.node_type(name)
      unless node_type
        raise Schemas::UnknownNodeTypeError.new(type.offset, name, @schema.keywords, @schema.families.keys)
      end

      @schema.node_member(node_type)
    end

    private def relation(type : Syntax::RefType) : Attributes::Relation?
      return nil unless type.relation

      role = type.role

      Attributes::Relation.new(
        role.try(&.name),
        type.opposite.try(&.name),
        type.opposite_role.try(&.name),
        role.try(&.position) || type.position,
      )
    end

    private def declare_value(
      primitive : String, default : Trees::Value?, at : Position,
      mark : Bool = false,
      data_type : Attributes::DataType? = nil,
    ) : Nil
      collection = @attribute.list || hash?
      refuse_id(at) if primitive != Schemas::Schema::TYPE_ID || collection || mark

      items = [primitive] if collection
      types = [collection ? collection_type : primitive]
      declare_attribute(types, default || empty_collection, mark: mark, items: items, data_type: data_type)
    end

    private def given(literal : Syntax::LiteralType) : Trees::Value?
      return literal.default unless @attribute.list || hash?

      collected(Syntax::DefaultsType.new([Syntax::DefaultEntry.new(nil, literal)], literal.position))
    end

    private def collected(defaults : Syntax::DefaultsType) : Trees::Value
      primitive = defaults.primitive
      return Trees::Value.new(defaults.entries.to_h { |entry| keyed(entry, primitive) }) if hash?

      Trees::Value.new(defaults.entries.map { |entry| item(entry, primitive) })
    end

    private def keyed(entry : Syntax::DefaultEntry, primitive : String) : {String, Trees::Value}
      key = entry.key
      unless key
        given = shown(entry.value)
        raise Attributes::TypeMismatchError.new(entry.value.position, @attribute.name, [collection_type], given)
      end

      {key.default.as_s, typed(entry.value, primitive)}
    end

    private def item(entry : Syntax::DefaultEntry, primitive : String) : Trees::Value
      entry.key.try do |key|
        raise Attributes::TypeMismatchError.new(key.position, @attribute.name, [primitive], ENTRY)
      end

      typed(entry.value, primitive)
    end

    private def typed(literal : Syntax::LiteralType, primitive : String) : Trees::Value
      return literal.default if literal.primitive == primitive

      raise Attributes::TypeMismatchError.new(literal.position, @attribute.name, [primitive], shown(literal))
    end

    private def shown(literal : Syntax::LiteralType) : String
      literal.primitive.naming.article
    end

    private def declare_attribute(
      types : Array(String), default : Trees::Value?,
      mark : Bool = false,
      nodes : Array(String) = [] of String,
      kind : Attributes::AttributeType? = nil,
      list : Bool = false,
      items : Array(String)? = nil,
      pointing : Attributes::NodesMember? = nil,
      relation : Attributes::Relation? = nil,
      data_type : Attributes::DataType? = nil,
    ) : Nil
      return if @before_file && @schema.declared?(@keyword, @attribute.name)

      attribute = Attributes::Attribute.new(
        @attribute.key || @schema.attribute_key(@keyword, @attribute.name, @attribute.exact),
        attribute_type: kind || attribute_type(mark, !nodes.empty?, pointing),
        collection: collection(items, list),
        node_types: pointing.try(&.node_types) || nodes,
        data_type: data_type || Attributes::DataType.first(items || types),
        optional: @attribute.optional,
        default: default,
        required: required_at,
        relation: relation,
        declared: @attribute.position,
        pointing: pointing,
      )
      given = @attribute.default.try { |value| attribute.held_value(value) }
      return @schema.declare(@keyword, attribute) unless given

      attribute = attribute.copy_with(default: given)
      @schema.declare(@keyword, attribute)
      node_type = @keyword.try { |keyword| @schema.node_type(keyword) } || @schema.root
      Trees::TreeTypeCheck.new(@schema).check_default(node_type, attribute).each do |mismatch|
        @errors << mismatch.error(@attribute.position)
      end
    end

    private def attribute_type(
      mark : Bool,
      node : Bool,
      pointing : Attributes::NodesMember?,
    ) : Attributes::AttributeType
      return Attributes::AttributeType::Ref if pointing
      return Attributes::AttributeType::NodeType if node
      return Attributes::AttributeType::Mark if mark

      Attributes::AttributeType::DataType
    end

    private def collection(items : Array(String)?, list : Bool) : Attributes::Collection
      return Attributes::Collection::Hash if hash?
      return Attributes::Collection::List if items || list

      Attributes::Collection::Single
    end

    private def refuse_source_only(
      at : Position, kind : Attributes::AttributeType,
      relation : Bool = false,
    ) : Nil
      raise SourceOnlyAttributeError.new(at, @attribute.name, kind, relation) unless @tree.holds?(kind)
    end

    private def refuse_id(at : Position) : Nil
      return unless @schema.id?(@attribute.name)

      raise Schemas::IdTypeError.new(at, @keyword || Schemas::Schema::ROOT_NAME, @attribute.name)
    end

    private def hash? : Bool
      !@attribute.hash.nil?
    end

    private def collection_type : String
      hash? ? Schemas::Schema::TYPE_HASH : Schemas::Schema::TYPE_LIST
    end

    private def empty_collection : Trees::Value?
      return EMPTY_HASH if hash?

      EMPTY_LIST if @attribute.list
    end

    private def required_at : Position?
      return @attribute.position if @attribute.required

      @attribute.optional || @attribute.list || hash? ? nil : @attribute.position
    end
  end
end
