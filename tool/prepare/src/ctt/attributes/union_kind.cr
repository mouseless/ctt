module Ctt::Attributes
  abstract struct UnionKind
    struct Value < UnionKind
    end

    struct Extension < UnionKind
      def attribute_type : AttributeType
        AttributeType::NodeType
      end
    end

    struct Mixed < UnionKind
      def value_given?(value : Declarations::Value, schema : Schemas::Schema) : Bool
        return false if value.kind.none? || value.kind.block?
        value.type_name.try { |type| return schema.node_type(type.text).nil? }

        !(value.kind.name? && !value.auto? && schema.node_type(value.text))
      end

      def configures?(value : Declarations::Value) : Bool
        return false if value.list.nil?

        named = value.args.first? || return true

        !(Functions::Move.id_name(named.syntax) || named.kind.call? && named.text == Functions::Select::NAME)
      end

      def item_given?(value : Declarations::Value, schema : Schemas::Schema) : Bool
        value_given?(value, schema) && !value.kind.empty? && !value.auto? && value.list.nil?
      end

      def read(union : UnionType, attribute : Attribute, schema : Schemas::Schema) : Functions::Given?
        keyword = Functions::Given.keyword(attribute, schema)
        shape = Functions::Given::SHAPES[attribute.collection]

        Functions::Given.new(values: union.value_types, shape: shape, or_node: keyword)
      end
    end

    def self.of(value_types : Array(DataType), node_types : Array(String), marks : Array(DataType)) : UnionKind
      return Value.new if node_types.empty? && (marks.empty? || marks.size == value_types.size)
      return Extension.new if value_types.empty?

      Mixed.new
    end

    def attribute_type : AttributeType
      AttributeType::DataType
    end

    def value_given?(value : Declarations::Value, schema : Schemas::Schema) : Bool
      false
    end

    def item_given?(value : Declarations::Value, schema : Schemas::Schema) : Bool
      false
    end

    def configures?(value : Declarations::Value) : Bool
      false
    end

    def read(union : UnionType, attribute : Attribute, schema : Schemas::Schema) : Functions::Given?
    end
  end
end
