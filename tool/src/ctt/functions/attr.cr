require "./function"

module Ctt::Functions
  struct Attr < ReadingFunction
    NAME = "attr"

    def arguments : Range(Int32, Int32)
      1..2
    end

    def calls : Enumerable(String)
      {NAME, Keys::NAME, Select::NAME, First::NAME}
    end

    def check(call : Syntax::Value, checking : Checking) : Nil
      read_on = checking.node_type
      call.from.first?.try { |of| read_on = checked_of(of, checking) }
      checking.schema.try { |schema| check_attribute(call.args.first, read_on, schema) }

      call.args.skip(1).each { |argument| Functions.check(argument, checking) if argument.kind.call? }
    end

    private def checked_of(of : Syntax::Value, checking : Checking) : Domain::NodeType?
      raise OfValueError.new(of.position, Transforming::ValueChecker.describe(of)) unless of.kind.call?

      Functions.check(of, checking)
      given = Functions.given(of, checking) || return nil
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

    private def given_on(name : String, node_type : Domain::NodeType, schema : Domain::Schema) : Given?
      schema.parent(node_type, name).try { |parent| return Given.nodes(parent.keyword) }
      field = node_type.field(name)
      unless field
        return node_type.id?(name) ? Given.values([Domain::Schema::TYPE_ID]) : nil
      end

      node_type.references[field]?.try { |pointed| return Given.nodes(Domain::Naming.kebab(pointed)) }
      schema.held(node_type, field).try { |held| return Given.nodes(held.keyword) }
      types = node_type.declared_types(field)
      return nil if types.empty?
      return Given.values(types, GivenShape::Hash) if node_type.hash?(field)
      return Given.values(types, GivenShape::List) if node_type.items.has_key?(field)

      Given.values(types)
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

    def evaluate(call : Syntax::Value, context : Context) : Result
      target = context.node
      if of = call.from.first?
        result = Functions.evaluate(of, context)
        return result if result.error
        return too_many(of, result.nodes) if result.nodes.size > 1

        target = result.nodes.first?
      end

      found = target.try { |read| read(read, call.args.first.text, context.earlier) }
      return found if found

      call.args[1]?.try { |fallback| Functions.evaluate(fallback, context) } || Result.new
    end

    private def too_many(of : Syntax::Value, nodes : Array(Domain::Node)) : Result
      keyword = nodes.first.node_type.keyword

      Result.new(error: Transforming::TooManyNodesError.new(of.position, Syntax::Value::OF, keyword, nodes))
    end

    private def read(node : Domain::Node, name : String, earlier : Earlier) : Result?
      node_type = node.node_type
      field = node_type.field(name)
      linked = field ? !node_type.holds_values?(field) : !node_type.id?(name)
      if linked
        nodes = node.related(name)

        return nodes.empty? ? nil : Result.new(nodes: nodes)
      end

      value = field && earlier.has_key?({node, field}) ? earlier[{node, field}] : node.field(name)
      return Result.new(value) if value && !value.raw.nil?

      Result.new(JSON::Any.new(node.id.text)) if node_type.id?(name)
    end
  end
end
