require "./simple_selector"

module Ctt::Selectors
  struct TypeSelector < SimpleSelector
    getter? pseudo : Bool

    def initialize(
      name : String, position : Position,
      @pseudo : Bool = false,
    )
      super(name, position)
    end

    def matches?(node : Trees::Node) : Bool
      node.node_type_id == id
    end

    def failure(node : Trees::Node) : Miss
      Miss.new.text("expected type to be ").value(to_s).text(" but it is ").value(node.node_type.keyword)
    end

    def to_s(io : IO) : Nil
      io << ':' if pseudo?
      io << name
    end
  end
end
