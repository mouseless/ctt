require "./function"

module Ctt::Functions
  struct Content < ReadingFunction
    NAME = "content"

    def arguments : Range(Int32, Int32)
      0..0
    end

    def check(call : Declarations::Value, checking : Checking) : Nil
    end

    def given(call : Syntax::Value, checking : Checking) : Given?
      node_type = checking.node_type
      place = checking.place || return Given.nodes(node_type.try(&.keyword) || Given::NODE)
      attribute = node_type.try(&.attribute_named(place.attribute)) || return nil
      return Given.read(attribute, checking.schema) unless place.entries && attribute.holds_values?

      Given.values(attribute.data_types, GivenShape::Entry)
    end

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
