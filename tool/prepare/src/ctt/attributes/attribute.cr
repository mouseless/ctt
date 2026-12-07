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
    default : Trees::Value? = nil,
    required : Position | String | Nil = nil,
    relation : Relation? = nil,
    declared : Position | String | Nil = nil do
    def data_types : Array(DataType)
      data_type.try { |type| [type] } || [] of DataType
    end

    def data_type_names : Array(String)
      data_types.map(&.name)
    end

    def item_names : Array(String)
      holds_values? ? data_type_names : [node_type.not_nil!.naming.kebab]
    end

    def type_names : Array(String)
      case collection
      in .single? then data_type_names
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

      "a #{collection.hash? ? "hash" : "list"} of #{word.wording.plural}"
    end

    def json? : Bool
      data_type.is_a?(JsonType)
    end

    def holds_json? : Bool
      json? && collection.single?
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

      type = data_type || return nil

      {list ? "#{several} #{type.shown_plural}" : type.shown, list}
    end

    def values_in(value : JSON::Any) : Array(JSON::Any)?
      collection.hash? ? value.as_h?.try(&.values) : value.as_a?
    end

    def empty_value(syntax : Syntax::Declaration) : Trees::Value
      return Trees::Value.new({} of String => Trees::Value) if collection.hash?
      return Trees::Value.new([] of Trees::Value) if collection.list?

      type = data_type || return Trees::Value.new({} of String => Trees::Value)

      type.empty || raise NoEmptyValueError.new(syntax.value.position, syntax.property, type.name)
    end
  end
end
