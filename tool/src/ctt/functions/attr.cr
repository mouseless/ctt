require "./function"

module Ctt::Functions
  # `attr(name)`: the node's attribute as earlier orders left it, a generated
  # ID too, or its fallback, `attr(name, "none")`; `of` isn't built yet.
  struct Attr < ValueFunction
    NAME = "attr"

    def calls : Enumerable(String)
      {NAME, Keys::NAME}
    end

    def check(call : Syntax::Value, node_type : Domain::NodeType?, schema : Domain::Schema?) : Nil
      schema.try { |known| check_attribute(call.args.first, node_type, known) }
      call.args.skip(1).each do |argument|
        Functions.check_value(argument, node_type, schema) if argument.kind.call?
      end
    end

    # The node type's attribute, or a shadow one: its ID, generated too, or
    # its parent, named after a node type; in a rule naming no type, some
    # node type's.
    private def check_attribute(name : Syntax::Value, node_type : Domain::NodeType?, schema : Domain::Schema) : Nil
      text = name.text
      return if schema.node_type(text)

      if node_type
        return if node_type.field(text) || node_type.id?(text)

        fields = node_type.fields.map { |field| Domain::Naming.kebab(field) }
        raise Transforming::UnknownAttributeError.new(name.position, node_type.keyword, text, fields)
      end

      node_types = schema.node_types.values
      return if node_types.any? { |any| any.field(text) || any.id?(text) }

      fields = node_types.flat_map(&.fields).uniq.map { |field| Domain::Naming.kebab(field) }
      raise Transforming::AnyNodeTypeAttributeError.new(name.position, text, fields)
    end

    def value(call : Syntax::Value, node : Domain::Node) : JSON::Any?
      name = call.args.first.text
      found = node.field(name)
      found ||= JSON::Any.new(node.id.text) if node.node_type.id?(name)

      found || call.args[1]?.try { |fallback| Functions.value(fallback, node) }
    end
  end
end
