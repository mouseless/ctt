module Ctt::Selectors
  struct TypeSelector
    def matches?(node : Trees::Node) : Bool
      node.node_type_id == id
    end

    def failure(node : Trees::Node) : Miss
      Miss.new.text("expected type to be ").value(to_s).text(" but it is ").value(node.node_type.keyword)
    end
  end
end
