require "./filter"

module Bake::Filters
  # The node's kind: the element in enrich targets (`type`), a pseudo-class
  # in compose ones (`:method`).
  struct KindFilter < Filter
    getter? pseudo : Bool

    def initialize(name : String, position : Position, @pseudo : Bool = false)
      super(name, position)
    end

    def matches?(node : Domain::Node) : Bool
      node.kind_id == id
    end

    def failure(node : Domain::Node) : Miss
      Miss.new.text("expected kind to be ").value(to_s).text(" but it is ").value(node.kind.keyword)
    end

    def to_s(io : IO) : Nil
      io << ':' if pseudo?
      io << name
    end
  end
end
