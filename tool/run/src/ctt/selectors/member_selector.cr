module Ctt::Selectors
  abstract struct MemberSelector
    def matches?(node : Trees::Node) : Bool
      node.node_type.member_of?(id)
    end

    def failure(node : Trees::Node) : Miss
      Miss.new.text("expected ").value(to_s).text(" but ").value(node.node_type.keyword)
        .text(" is no member of ").value(name)
    end
  end

  struct FamilySelector
    def match_node(node : Trees::Node) : Trees::Node?
      node
    end
  end
end
