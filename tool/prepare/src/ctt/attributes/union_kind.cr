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
      def splits?(union : UnionType, collection : Collection, checker : UnionChecker) : Bool
        schema = checker.selectors.schema
        return checker.values.all? { |each| checker.value_item?(each) } if collection.single?
        return false unless collection.list? && union.node_types.empty? && union.marks_or_values?

        checker.written? && !checker.marks_take?
      end

      def value_given?(value : Declarations::Value, schema : Schemas::Schema) : Bool
        return false if value.kind.none? || value.kind.block?
        named = value.named_type || return true

        schema.node_type(named.text).nil?
      end

      def configures?(value : Declarations::Value) : Bool
        return false if value.list.nil?
        return true if value.args.empty?

        value.args.any? { |argument| names_value?(argument) }
      end

      private def names_value?(argument : Declarations::Value) : Bool
        return false if argument.kind.name? && Functions::Positioning::WORDS.includes?(argument.text)
        return false if Functions::Move.id_name(argument.syntax)
        return argument.args.any? { |each| names_value?(each) } if neighbour?(argument)

        !(argument.kind.call? && argument.text == Functions::Select::NAME)
      end

      private def neighbour?(argument : Declarations::Value) : Bool
        argument.kind.call? && Functions::Positioning::NEIGHBOURS.includes?(argument.text)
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

    def splits?(union : UnionType, collection : Collection, checker : UnionChecker) : Bool
      false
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
