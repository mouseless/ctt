require "./simple_selector"

module Bake::Selectors
  # The node's type: a type selector (`class`), or a pseudo-extension
  # (`:method`), which a source node refuses.
  struct TypeSelector < SimpleSelector
    getter? pseudo : Bool

    def initialize(name : String, position : Position, @pseudo : Bool = false)
      super(name, position)
    end

    def matches?(node : Domain::Node) : Bool
      node.node_type_id == id
    end

    def failure(node : Domain::Node) : Miss
      Miss.new.text("expected type to be ").value(to_s).text(" but it is ").value(node.node_type.keyword)
    end

    def to_s(io : IO) : Nil
      io << ':' if pseudo?
      io << name
    end
  end
end
