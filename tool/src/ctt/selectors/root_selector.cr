require "./simple_selector"

module Ctt::Selectors
  struct RootSelector < SimpleSelector
    NAME = "root"

    def matches?(node : Trees::Node) : Bool
      node.root?
    end

    def failure(node : Trees::Node) : Miss
      Miss.new.text("expected ").value(to_s).text(" but it is ").value(node.node_type.keyword)
    end

    def to_s(io : IO) : Nil
      io << ':' if name == NAME
      io << name
    end
  end
end
