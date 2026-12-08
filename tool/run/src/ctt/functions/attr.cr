module Ctt::Functions
  struct Attr
    def evaluate(call : Declarations::Value, context : Context) : Result
      target = context.node unless context.sourceless
      if of = call.from.first?
        result = of.evaluate(context)
        return result if result.error
        return too_many(of, result.nodes) if result.nodes.size > 1

        target = result.nodes.first?
      end

      found = target.try { |read| read(read, call.args.first.text, context.earlier) }
      return found if found

      call.args[1]?.try { |fallback| fallback.evaluate(context) } || Result.new
    end

    private def too_many(of : Declarations::Value, nodes : Array(Trees::Node)) : Result
      keyword = nodes.first.node_type.keyword

      Result.new(error: CrossLinks::TooManyNodesError.new(of.position, Syntax::Value::OF, keyword, nodes))
    end

    private def held(value : Trees::Value, attribute : Attributes::Attribute?) : Result
      return Result.new(value) unless attribute

      Result.new(value, text: attribute.texts_only?, named: attribute.holds_names?)
    end

    private def read(node : Trees::Node, name : String, earlier : Earlier) : Result?
      node_type = node.node_type
      attribute = node_type.attribute_named(name)
      attribute_key = attribute.try(&.key)
      linked = attribute ? !attribute.holds_values? : !node_type.id?(name)
      if linked
        nodes = node.related(name)

        return nodes.empty? ? nil : Result.new(nodes: nodes)
      end

      value = if attribute_key
                earlier.value(node, attribute_key) { node.attribute_value(name) }
              else
                node.attribute_value(name)
              end
      return held(value, attribute) if value && !value.none?

      return nil unless node_type.id?(name)

      node.id_value.try { |id| Result.new(id) }
    end
  end
end
