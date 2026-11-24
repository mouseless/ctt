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

  record Attribute,
    key : String,
    attribute_type : AttributeType = AttributeType::DataType,
    collection : Collection = Collection::Single,
    node_type : String? = nil,
    data_type : DataType? = nil,
    optional : Bool = false,
    default : JSON::Any? = nil,
    required : Position | String | Nil = nil do
    def data_types : Array(DataType)
      data_type.try { |type| [type] } || [] of DataType
    end

    def data_type_names : Array(String)
      data_types.map(&.name)
    end

    def type_names : Array(String)
      case collection
      in .single? then data_type_names
      in .list?   then [Schemas::Schema::TYPE_LIST]
      in .hash?   then [Schemas::Schema::TYPE_HASH]
      end
    end

    def holds_values? : Bool
      attribute_type.data_type? || attribute_type.mark?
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
      several = "a #{collection.hash? ? "hash" : "list"} of"
      return {list ? "#{several} marks" : "a mark", list} if attribute_type.mark?

      primitive = data_type.try(&.name) || return nil

      {list ? "#{several} #{primitive}s" : primitive.naming.article, list}
    end

    def values_in(value : JSON::Any) : Array(JSON::Any)?
      collection.hash? ? value.as_h?.try(&.values) : value.as_a?
    end

    def mismatch(value : JSON::Any, position : Position, declaration : Syntax::Declaration) : Error?
      type = data_type || return nil
      items = value.as_a? || [value]
      foreign = items.find { |item| !type.takes?(item) }
      return nil if foreign.nil? || foreign.as_h?

      shown = type.shown_refused(foreign) || DataType.shown(foreign)
      TypeMismatchError.new(position, declaration.property, [type.name], shown)
    end

    def empty_value(declaration : Syntax::Declaration) : JSON::Any
      return JSON::Any.new({} of String => JSON::Any) if collection.hash?
      return JSON::Any.new([] of JSON::Any) if collection.list?

      type = data_type || return JSON::Any.new({} of String => JSON::Any)

      type.empty || raise NoEmptyValueError.new(declaration.value.position, declaration.property, type.name)
    end
  end
end
