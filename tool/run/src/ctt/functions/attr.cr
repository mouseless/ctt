module Ctt::Functions
  struct Attr
    def evaluate(call : Declarations::Value, context : Context) : Result
      target = context.node unless context.sourceless
      if of = call.from.first?
        result = of.evaluate(context)
        return result if result.error
        return too_many(of, result.nodes) if result.nodes.size > 1
        return valued(of, result.value) if result.nodes.empty? && result.value.try { |held| !held.none? }

        target = result.nodes.first?
      end

      found = target.try { |read| read(read, call.args.first.text, context.earlier) }
      return found if found

      call.args[1]?.try { |fallback| fallback.evaluate(context) } || Result.new
    end

    private def valued(of : Declarations::Value, value : Trees::Value?) : Result
      Result.new(error: OfValueError.new(of.position, Attributes::DataType.shown(value.not_nil!)))
    end

    private def too_many(of : Declarations::Value, nodes : Array(Trees::Node)) : Result
      keyword = nodes.first.node_type.keyword

      Result.new(error: CrossLinks::TooManyNodesError.new(of.position, Syntax::Value::OF, keyword, nodes))
    end

    private def held(value : Trees::Value, attribute : Attributes::Attribute?) : Result
      return Result.new(value) unless attribute

      Result.new(value, text: attribute.texts_only?, named: attribute.holds_names?)
    end

    private def mixed(node : Trees::Node, attribute : Attributes::Attribute) : Array(Listed)?
      return nil unless attribute.union && attribute.holds_nodes? && !attribute.collection.single?

      items = node.held(attribute.key)
      items.map { |item| Functions.listed(item) } unless items.all?(Trees::Node)
    end

    private def read(node : Trees::Node, name : String, earlier : Earlier) : Result?
      node_type = node.node_type
      attribute = node_type.attribute_named(name)
      attribute_key = attribute.try(&.key)
      linked = attribute ? !attribute.holds_values? : !node_type.id?(name)
      nodes = node.related(name) if linked || attribute.try(&.holds_nodes?)
      if attribute && (items = mixed(node, attribute))
        return Result.new(nodes: nodes, items: items) if nodes && !nodes.empty?

        return Result.new(listed_value(node, attribute), items: items)
      end
      return Result.new(nodes: nodes) if nodes && !nodes.empty?
      return nil if linked

      value = held_value(node, name, attribute_key, earlier)
      return held(value, attribute) if value && !value.none?

      return nil unless node_type.id?(name)

      node.id_value.try { |id| Result.new(id) }
    end

    private def listed_value(node : Trees::Node, attribute : Attributes::Attribute) : Trees::Value?
      node.values[attribute.key]?.as?(Trees::Items).try(&.value(attribute.collection.hash?))
    end

    private def held_value(
      node : Trees::Node,
      name : String,
      attribute_key : String?,
      earlier : Earlier,
    ) : Trees::Value?
      return node.attribute_value(name) unless attribute_key

      earlier.value(node, attribute_key) { node.attribute_value(name) }
    end
  end
end
