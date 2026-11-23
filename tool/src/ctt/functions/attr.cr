require "./function"

module Ctt::Functions
  struct Attr < ValueFunction
    NAME = "attr"

    def arguments : Range(Int32, Int32)
      1..2
    end

    def calls : Enumerable(String)
      {NAME, Keys::NAME}
    end

    def check(call : Syntax::Value, node_type : Domain::NodeType?, schema : Domain::Schema?) : Nil
      schema.try { |known| check_attribute(call.args.first, node_type, known) }
      call.args.skip(1).each do |argument|
        Functions.check_value(argument, node_type, schema) if argument.kind.call?
      end
    end

    def given(call : Syntax::Value, node_type : Domain::NodeType, schema : Domain::Schema) : Given?
      name = call.args.first.text
      schema.parent(node_type, name).try { |parent| return Given.new([parent.keyword], GivenShape::Node) }
      field = node_type.field(name)
      unless field
        return node_type.id?(name) ? Given.new([Domain::Schema::TYPE_ID]) : nil
      end
      return nil if node_type.references.has_key?(field)

      schema.held(node_type, field).try { |held| return Given.new([held.keyword], GivenShape::Node) }
      types = node_type.declared_types(field)
      return nil if types.empty?
      return Given.new(types, GivenShape::Hash) if node_type.hash?(field)
      return Given.new(types, GivenShape::List) if node_type.items.has_key?(field)

      Given.new(types)
    end

    def fallbacks(call : Syntax::Value) : Array(Syntax::Value)
      call.args[1..]
    end

    private def check_attribute(name : Syntax::Value, node_type : Domain::NodeType?, schema : Domain::Schema) : Nil
      text = name.text
      if node_type
        return if schema.readable?(node_type, text, id: true)

        names = schema.readable_names(node_type)

        raise Transforming::UnknownAttributeError.new(name.position, node_type.keyword, text, names)
      end
      return if schema.node_type(text)
      return if schema.node_types.values.any? { |any| any.field(text) || any.id?(text) }

      raise Transforming::AnyNodeTypeAttributeError.new(name.position, text, schema.attribute_names)
    end

    def value(call : Syntax::Value, node : Domain::Node, earlier : Earlier) : JSON::Any?
      name = call.args.first.text
      found = read(node, name, earlier)
      found ||= JSON::Any.new(node.id.text) if node.node_type.id?(name)

      found || call.args[1]?.try { |fallback| Functions.value(fallback, node, earlier) }
    end

    private def read(node : Domain::Node, name : String, earlier : Earlier) : JSON::Any?
      field = node.node_type.field(name)
      return node.field(name) unless field && earlier.has_key?({node, field})

      earlier[{node, field}].try { |value| value unless value.raw.nil? }
    end
  end
end
