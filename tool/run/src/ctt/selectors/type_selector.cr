module Ctt::Selectors
  struct TypeSelector
    def matches?(node : Trees::Node) : Bool
      node.node_type_id == id
    end

    def failure(node : Trees::Node) : Miss
      return Miss.new.text("expected source type to be ").value(name).text(" but it is ").value(node.node_type.keyword) if pseudo?

      Miss.new.text("expected type to be ").value(to_s).text(" but it is ").value(node.node_type.keyword)
    end
  end
end
