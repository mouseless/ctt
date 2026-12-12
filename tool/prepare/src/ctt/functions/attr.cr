module Ctt::Functions
  struct Attr
    def check(call : Declarations::Value, checking : Checking) : Nil
      schema = checking.schema
      read_on = checking.node_type
      members = read_on.try { |node_type| [schema.node_member(node_type)] of Attributes::NodesMember }
      call.from.first?.try { |of| members = checked_of(of, checking) }
      check_read(call.args.first, members || [schema.every_node_member] of Attributes::NodesMember, checking)

      call.args.skip(1).each { |argument| Functions.check(argument, checking) }
    end

    private def checked_of(of : Declarations::Value, checking : Checking) : Array(Attributes::NodesMember)?
      raise OfValueError.new(of.position, of.describe) unless of.kind.call?

      Functions.check(of, checking)
      given = of.given(checking) || return nil
      raise OfValueError.new(of.position, given.shown) unless given.reaches_nodes?

      given.value_or_warn(of, Syntax::Value::OF, checking.selectors)
      given.members.try { |members| return members }
      schema = checking.schema
      node_type = given.any_node.try { |keyword| schema.node_type(keyword) } || return nil

      [schema.node_member(node_type)] of Attributes::NodesMember
    end

    private def check_read(
      name : Declarations::Value, members : Array(Attributes::NodesMember), checking : Checking,
    ) : Nil
      schema = checking.schema
      return if members.any?(&.reads?(name.position, name.text, schema))

      members.each(&.check_read(name.position, name.text, schema, checking.read_tree))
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

    def attribute_read(call : Syntax::Value) : Syntax::Value?
      call.args.first
    end

    def arguments : Range(Int32, Int32)
      1..2
    end
  end
end
