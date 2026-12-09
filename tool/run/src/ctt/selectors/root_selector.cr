module Ctt::Selectors
  struct RootSelector
    def match_node(node : Trees::Node) : Trees::Node?
      node
    end

    def matches?(node : Trees::Node) : Bool
      node.root?
    end

    def failure(node : Trees::Node) : Miss
      Miss.new.text("expected ").value(to_s).text(" but it is ").value(node.node_type.keyword)
    end
  end
end
