require "./function"

module Ctt::Functions
  struct Content < ReadingFunction
    NAME = "content"

    def arguments : Range(Int32, Int32)
      0..0
    end

    def calls : Enumerable(String)
      [] of String
    end

    def check(call : Syntax::Value, checking : Checking) : Nil
    end

    def given(call : Syntax::Value, checking : Checking) : Given?
      node_type = checking.node_type
      place = checking.place || return Given.nodes(node_type.try(&.keyword) || Given::NODE)
      field = node_type.try(&.field(place.attribute)) || return nil
      linked = node_type.not_nil!.references[field]? || node_type.not_nil!.held(field)
      return Given.nodes(Domain::Naming.kebab(linked)) if linked

      types = node_type.not_nil!.declared_types(field)
      return Given.values(types, GivenShape::Entry) if place.entries
      return Given.values(types, GivenShape::Hash) if node_type.not_nil!.hash?(field)
      return Given.values(types, GivenShape::List) if node_type.not_nil!.items.has_key?(field)

      Given.values(types)
    end

    def evaluate(call : Syntax::Value, context : Context) : Result
      context.entry.try { |entry| return Result.new(entry[1], entry: entry) }
      place = context.place || return Result.new(nodes: [context.node])
      node = context.node
      field = node.node_type.field(place)
      return Result.new(nodes: node.related(place)) unless field && node.node_type.holds_values?(field)

      value = field && context.earlier.has_key?({node, field}) ? context.earlier[{node, field}] : node.field(place)

      Result.new(value.try { |held| held unless held.raw.nil? })
    end
  end
end
