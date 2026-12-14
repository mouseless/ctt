module Ctt::Functions
  struct Content
    def evaluate(call : Declarations::Value, context : Context) : Result
      context = context.applying.try(&.context) || context
      context.entry.try { |entry| return Result.new(entry[1], entry: entry) }
      context.held.try { |held| return Result.new(held) }
      place = context.place || return context.sourceless ? Result.new : Result.new(nodes: [context.node])
      node = context.node
      attribute = node.node_type.attribute_named(place)
      return Result.new(nodes: node.related(place)) unless attribute && attribute.holds_values?

      attribute_key = attribute.key
      value = context.earlier.value(node, attribute_key) { node.attribute_value(place) }

      Result.new(value.try { |held| held unless held.none? })
    end
  end
end
