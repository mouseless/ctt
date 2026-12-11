module Ctt::Functions
  struct Attr
    def check(call : Declarations::Value, checking : Checking) : Nil
      read_on = checking.node_type
      call.from.first?.try { |of| read_on = checked_of(of, checking) }
      check_attribute(call.args.first, read_on, checking)

      call.args.skip(1).each { |argument| Functions.check(argument, checking) }
    end

    private def checked_of(of : Declarations::Value, checking : Checking) : Schemas::NodeType?
      raise OfValueError.new(of.position, of.describe) unless of.kind.call?

      Functions.check(of, checking)
      given = of.given(checking) || return nil
      raise OfValueError.new(of.position, given.shown) unless given.reaches_nodes?

      given.value_or_warn(of, Syntax::Value::OF, checking.selectors)
      given.any_node.try { |keyword| checking.schema.node_type(keyword) }
    end

    def given(call : Declarations::Value, checking : Checking) : Given?
      schema = checking.schema
      name = call.args.first.text
      if of = call.from.first?
        keyword = of.given(checking).try(&.any_node) || return nil
        read_on = schema.node_type(keyword) || return nil

        return given_on(name, read_on, schema)
      end
      read_on = checking.node_type
      return given_on(name, read_on, schema) if read_on

      agreed(name, schema) if checking.read_tree
    end

    private def agreed(name : String, schema : Schemas::Schema) : Given?
      declaring = schema.node_types_and_root.select { |node_type| schema.readable?(node_type, name, id: true) }
      givens = declaring.map { |node_type| given_on(name, node_type, schema) }
      first = givens.first? || return nil

      return first if givens.all?(&.==(first))

      merged(givens)
    end

    private def merged(givens : Array(Given?)) : Given?
      read = givens.compact
      return nil unless read.size == givens.size && read.all?(&.only_values?)

      shape = read.first.shape
      return nil unless read.all?(&.shape.==(shape))

      types = Attributes::DataType.flat(read.flat_map { |given| given.values.not_nil! }).uniq
      members = types.map { |type| Attributes::ValueMember.new(type).as(Attributes::UnionMember) }
      Given.values([Attributes::UnionType.new(members).as(Attributes::DataType)], shape)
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
      checking : Checking,
    ) : Nil
      schema = checking.schema
      text = name.text
      if node_type
        node_type.check_name(text, name.position)
        return if schema.readable?(node_type, text, id: true)

        names = schema.readable_names(node_type)

        raise Attributes::UnknownAttributeError.new(name.position, node_type.keyword, text, names)
      end
      return if schema.node_type(text) || text == Schemas::Schema::ROOT_NAME
      return if schema.node_types_and_root.any? { |any| any.attribute_key(text) || any.id?(text) }

      raise Selectors::AnyNodeTypeAttributeError.new(name.position, text, schema.attribute_names, checking.read_tree)
    end

    def attribute_read(call : Syntax::Value) : Syntax::Value?
      call.args.first
    end

    def arguments : Range(Int32, Int32)
      1..2
    end
  end
end
