module Ctt::Functions
  struct Content
    def evaluate(call : Syntax::Value, context : Context) : Result
      context.entry.try { |entry| return Result.new(entry[1], entry: entry) }
      place = context.place || return Result.new(nodes: [context.node])
      node = context.node
      attribute = node.node_type.attribute_named(place)
      return Result.new(nodes: node.related(place)) unless attribute && attribute.holds_values?

      attribute_key = attribute.key
      earlier = context.earlier
      value = earlier.has_key?({node, attribute_key}) ? earlier[{node, attribute_key}] : node.attribute_value(place)

      Result.new(value.try { |held| held unless held.raw.nil? })
    end
  end
end
