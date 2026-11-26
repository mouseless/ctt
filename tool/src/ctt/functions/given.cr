module Ctt::Functions
  enum GivenShape
    Value
    List
    Hash
    Entry
  end

  record Given,
    node : String? = nil,
    values : Array(Attributes::DataType)? = nil,
    shape : GivenShape = GivenShape::Value,
    either : Bool = false,
    several : Bool = false do
    NODE  = "node"
    VALUE = "a value"
    ENTRY = "a hash entry"

    SHAPES = {
      Attributes::Collection::Single => GivenShape::Value,
      Attributes::Collection::List   => GivenShape::List,
      Attributes::Collection::Hash   => GivenShape::Hash,
    }

    def self.nodes(keyword : String) : Given
      Given.new(node: keyword)
    end

    def self.values(
      types : Array(Attributes::DataType),
      shape : GivenShape = GivenShape::Value,
    ) : Given
      Given.new(values: types, shape: shape)
    end

    def self.text(
      shape : GivenShape = GivenShape::Value,
    ) : Given
      values([Attributes::StringType.new.as(Attributes::DataType)], shape)
    end

    def self.either : Given
      Given.new(either: true)
    end

    def self.read(attribute : Attributes::Attribute, schema : Schemas::Schema?) : Given
      return values(attribute.data_types, SHAPES[attribute.collection]) if attribute.holds_values?

      named = attribute.node_type.not_nil!.naming.kebab
      return nodes(named) if attribute.attribute_type.ref?

      nodes(schema.try(&.node_type(attribute)).try(&.keyword) || named)
    end

    def reaches_nodes? : Bool
      !node.nil? || either
    end

    def only_values? : Bool
      node.nil? && !either
    end

    def shown : String
      node.try { |keyword| return keyword.naming.article }
      return "a node or a value" unless values

      shown_values
    end

    def shown_item : String
      values.try(&.first?).try { |type| type.name.naming.article } || VALUE
    end

    def shown_values : String
      case shape
      in .list?  then "a list"
      in .hash?  then "a hash"
      in .entry? then ENTRY
      in .value? then shown_item
      end
    end

    def shown_misfit(collection : Attributes::Collection, types : Array(Attributes::DataType)) : String?
      return nil if either

      case shape
      in .hash?  then return "a hash" if collection.single?
      in .list?  then return "a list" if collection.hash? || (several && collection.single?)
      in .entry? then nil
      in .value?
        return values.try(&.first?).try { |type| type.name.naming.article } if collection.hash?
      end

      values.try(&.find { |type| !takes?(types, type) }).try { |type| type.name.naming.article }
    end

    private def takes?(types : Array(Attributes::DataType), type : Attributes::DataType) : Bool
      return true if types.empty? || types.includes?(type)

      type.numeric? && types.any?(&.numeric?)
    end

    def check_ref(
      declaration : Syntax::Declaration,
      call : Syntax::Value,
      pointed : String,
    ) : Nil
      return unless values

      raise Attributes::TypeMismatchError.new(call.position, declaration.property, [pointed], shown_item)
    end

    def shown_misfit_nodes(items : Array(String)) : String?
      return shown_item if only_values?

      keyword = node
      return nil if keyword.nil? || keyword == NODE || items.includes?(keyword)

      keyword.naming.article
    end

    def shown_misfit_values(items : Array(String)) : String?
      node.try { |keyword| return keyword.naming.article }

      taken = items.compact_map { |name| Attributes::DataType.named(name) }
      values.try(&.find { |type| !takes?(taken, type) }).try { |type| type.name.naming.article }
    end
  end
end
