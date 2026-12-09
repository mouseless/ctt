module Ctt::Selectors
  struct TypeSelector
    def match_node(node : Trees::Node) : Trees::Node?
      pseudo? ? node.match_node : node
    end

    def matches?(node : Trees::Node) : Bool
      node.keyword_id == id
    end

    def failure(node : Trees::Node) : Miss
      if pseudo?
        expected = Miss.new.text("expected source type to be ").value(name)
        return expected.text(" but it is ").value(node.node_type.keyword)
      end

      Miss.new.text("expected type to be ").value(to_s).text(" but it is ").value(node.node_type.keyword)
    end
  end
end
