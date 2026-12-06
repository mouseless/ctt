module Ctt::Selectors
  struct RelSelector
    def matches?(node : Trees::Node) : Bool
      attribute = node.node_type.attribute_named(name) || return false
      return false unless attribute.relation

      !node.refs(attribute.key).empty?
    end

    def failure(node : Trees::Node) : Miss
      Miss.new.text("expected ").value(to_s).text(" but it has no #{name}")
    end

    def tested(miss : Miss, held : String, node : Trees::Node) : Miss
      miss.text(" but its #{held} has no #{name}")
    end
  end
end
