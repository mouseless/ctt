module Ctt::Attributes
  enum AttributeType
    DataType
    Mark
    NodeType
    Ref
  end

  enum Collection
    Single
    List
    Hash
  end

  class Attribute
    getter key : String
    getter attribute_type : AttributeType
    getter shape : CollectionShape?
    getter node_types : Array(String)
    getter data_type : DataType?
    getter optional : Bool
    getter default : Trees::Value?
    getter required : Position | String | Nil
    getter relation : Relation?
    getter declared : Position | String | Nil
    getter pointing : NodesMember?

    @flat : Array(DataType)?
    @enum_type : {EnumType?}?

    def initialize(
      @key : String,
      @attribute_type : AttributeType = AttributeType::DataType,
      @shape : CollectionShape? = nil,
      @node_types : Array(String) = [] of String,
      @data_type : DataType? = nil,
      @optional : Bool = false,
      @default : Trees::Value? = nil,
      @required : Position | String | Nil = nil,
      @relation : Relation? = nil,
      @declared : Position | String | Nil = nil,
      @pointing : NodesMember? = nil,
    )
    end

    def_equals_and_hash(
      @key,
      @attribute_type,
      @shape,
      @node_types,
      @data_type,
      @optional,
      @default,
      @required,
      @relation,
      @declared,
      @pointing,
    )

    def copy_with(
      key _key = @key,
      attribute_type _attribute_type = @attribute_type,
      shape _shape = @shape,
      node_types _node_types = @node_types,
      data_type _data_type = @data_type,
      optional _optional = @optional,
      default _default = @default,
      required _required = @required,
      relation _relation = @relation,
      declared _declared = @declared,
      pointing _pointing = @pointing,
    ) : Attribute
      Attribute.new(
        _key,
        _attribute_type,
        _shape,
        _node_types,
        _data_type,
        _optional,
        _default,
        _required,
        _relation,
        _declared,
        _pointing,
      )
    end

    def clone : Attribute
      Attribute.new(
        @key.clone,
        @attribute_type.clone,
        @shape.clone,
        @node_types.clone,
        @data_type.clone,
        @optional.clone,
        @default.clone,
        @required.clone,
        @relation.clone,
        @declared.clone,
        @pointing.clone,
      )
    end

    def collection : Collection
      shape.try(&.collection) || Collection::Single
    end

    def data_types : Array(DataType)
      data_type.try { |type| [type] } || [] of DataType
    end

    def flat_types : Array(DataType)
      @flat ||= DataType.flat(data_types)
    end

    def held_keywords : Array(String)
      node_types.map(&.naming.kebab)
    end

    def item_types : Taken
      holds_values? ? data_types : held_keywords
    end

    def types : Taken
      case collection
      in .single? then data_types
      in .list?   then [Schemas::Schema::TYPE_LIST]
      in .hash?   then [Schemas::Schema::TYPE_HASH]
      end
    end

    def shown_held : String
      held, _ = shown_value || return shown_nodes

      held
    end

    private def shown_nodes : String
      word = attribute_type.ref? ? (relation ? "relation" : "ref") : "child node"
      return "a #{word}" if collection.single?

      "#{several} #{word.wording.plural}"
    end

    def collection_name : String
      collection.hash? ? "hash" : "list"
    end

    def several : String
      "a #{collection_name} of"
    end

    def empty_collection : Trees::Value?
      case collection
      in .single? then nil
      in .list?   then Trees::Value.new([] of Trees::Value)
      in .hash?   then Trees::Value.new({} of String => Trees::Value)
      end
    end

    def packed(entries : Array({String, Trees::Value})) : Trees::Value
      return Trees::Value.new(entries.to_h) if collection.hash?
      return entries.last?.try(&.[1]) || Trees::NONE if collection.single?
      return Trees::NONE if entries.empty? && missing_empty?

      Trees::Value.new(entries.map(&.[1]))
    end

    def missing_empty? : Bool
      shape.try(&.missing_empty?) || false
    end

    def json? : Bool
      data_type.is_a?(JsonType)
    end

    def union : UnionType?
      data_type.as?(UnionType)
    end

    def takes_json? : Bool
      data_type.try(&.takes_json?) || false
    end

    def takes_null? : Bool
      takes_json? && shape.try(&.takes_null?) != false
    end

    def holds_names? : Bool
      !enum_type.nil?
    end

    def enum_type : EnumType?
      found = @enum_type ||= {holds_values? ? DataType.enum_of(flat_types) : nil}
      found[0]
    end

    def texts_only? : Bool
      types = flat_types

      holds_values? && !types.empty? && types.all?(StringType)
    end

    def holds_values? : Bool
      attribute_type.data_type? || attribute_type.mark?
    end

    def marks? : Bool
      attribute_type.mark? || union.try { |held| !held.marks.empty? } || false
    end

    def holds_nodes? : Bool
      !attribute_type.ref? && !node_types.empty?
    end

    def holds_children? : Bool
      return false if attribute_type.ref? || attribute_type.mark?

      attribute_type.node_type? || !node_types.empty? || union.try { |held| !held.node_types.empty? } || false
    end

    def holds_value_collection? : Bool
      holds_values? && !collection.single?
    end

    def holds_value_list? : Bool
      holds_values? && collection.list?
    end

    def holds_value_hash? : Bool
      holds_values? && collection.hash?
    end

    def attaches_values? : Bool
      holds_values? && !holds_nodes?
    end

    def extension? : Bool
      !attribute_type.data_type?
    end

    def required? : Bool
      !required.nil?
    end

    def shown_value : {String, Bool}?
      return nil unless holds_values?

      list = !collection.single?
      return {list ? "#{several} marks" : "a mark", list} if attribute_type.mark?

      type = data_type || return nil

      {list ? "#{several} #{type.shown_plural}" : type.shown, list}
    end

    def shown_value_alone : {String, Bool}?
      shown_value unless holds_nodes?
    end

    def values_in(value : Trees::Value) : Array(Trees::Value)?
      collection.hash? ? value.as_h?.try(&.values) : value.as_a?
    end

    def held_value(value : Trees::Value) : Trees::Value
      return value unless takes_json?
      return held_item(value) if collection.single?

      if entries = value.as_h?
        return Trees::Value.new(entries.transform_values { |entry| held_item(entry) }) if collection.hash?
      end
      items = value.as_a? || return held_item(value)

      Trees::Value.new(items.map { |item| held_item(item) })
    end

    def held_item(value : Trees::Value) : Trees::Value
      return value unless takes_json?
      return value if flat_types.any? { |type| !type.json? && type.takes?(value) }

      Trees::Value.json(value)
    end

    def empty_value(syntax : Syntax::Declaration) : Trees::Value
      empty_collection.try { |empty| return empty }

      type = data_type || return Trees::Value.new({} of String => Trees::Value)

      type.empty || raise NoEmptyValueError.new(syntax.value.position, syntax.property, type.shown)
    end
  end
end
