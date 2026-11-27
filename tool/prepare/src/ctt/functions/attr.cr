module Ctt::Functions
  struct Attr
    def check(call : Declarations::Value, checking : Checking) : Nil
      read_on = checking.node_type
      call.from.first?.try { |of| read_on = checked_of(of, checking) }
      checking.schema.try { |schema| check_attribute(call.args.first, read_on, schema) }

      call.args.skip(1).each { |argument| Functions.check(argument, checking) }
    end

    private def checked_of(of : Declarations::Value, checking : Checking) : Schemas::NodeType?
      raise OfValueError.new(of.position, of.describe) unless of.kind.call?

      Functions.check(of, checking)
      given = Functions.given(of.syntax, checking) || return nil
      raise OfValueError.new(of.position, given.shown) unless given.reaches_nodes?

      given.node.try { |keyword| checking.schema.try(&.node_type(keyword)) }
    end

    def given(call : Syntax::Value, checking : Checking) : Given?
      schema = checking.schema || return nil
      read_on = checking.node_type || return nil
      call.from.first?.try do |of|
        keyword = Functions.given(of, checking).try(&.node) || return nil
        read_on = schema.node_type(keyword) || return nil
      end

      given_on(call.args.first.text, read_on, schema)
    end

    private def given_on(name : String, node_type : Schemas::NodeType, schema : Schemas::Schema) : Given?
      schema.parent(node_type, name).try { |parent| return Given.nodes(parent.keyword) }
      attribute = node_type.attribute_named(name)
      unless attribute
        return node_type.id?(name) ? Given.text : nil
      end

      given = Given.read(attribute, schema)
      given unless given.values.try(&.empty?)
    end

    def fallbacks(call : Declarations::Value) : Array(Declarations::Value)
      call.args[1..]
    end

    private def check_attribute(
      name : Declarations::Value,
      node_type : Schemas::NodeType?,
      schema : Schemas::Schema,
    ) : Nil
      text = name.text
      if node_type
        return if schema.readable?(node_type, text, id: true)

        names = schema.readable_names(node_type)

        raise Attributes::UnknownAttributeError.new(name.position, node_type.keyword, text, names)
      end
      return if schema.node_type(text)
      return if schema.node_types.values.any? { |any| any.attribute_key(text) || any.id?(text) }

      raise Selectors::AnyNodeTypeAttributeError.new(name.position, text, schema.attribute_names)
    end

    def attribute_read(call : Syntax::Value) : Syntax::Value?
      call.args.first
    end

    def arguments : Range(Int32, Int32)
      1..2
    end
  end
end
