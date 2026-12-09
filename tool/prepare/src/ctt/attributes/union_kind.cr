module Ctt::Attributes
  abstract struct UnionKind
    struct Value < UnionKind
    end

    struct Extension < UnionKind
    end

    struct Mixed < UnionKind
      def value_given?(value : Declarations::Value, schema : Schemas::Schema) : Bool
        return false if value.kind.none? || value.kind.block? || value.type_name

        !(value.kind.name? && !value.auto? && schema.node_type(value.text))
      end

      def read(union : UnionType, attribute : Attribute, schema : Schemas::Schema) : Functions::Given?
        keyword = schema.node_types(attribute).first.keyword
        shape = Functions::Given::SHAPES[attribute.collection]

        Functions::Given.new(values: union.value_types, shape: shape, or_node: keyword)
      end
    end

    def self.of(value_types : Array(DataType), node_types : Array(String)) : UnionKind
      return Value.new if node_types.empty?
      return Extension.new if value_types.empty?

      Mixed.new
    end

    def value_given?(value : Declarations::Value, schema : Schemas::Schema) : Bool
      false
    end

    def read(union : UnionType, attribute : Attribute, schema : Schemas::Schema) : Functions::Given?
    end
  end
end
