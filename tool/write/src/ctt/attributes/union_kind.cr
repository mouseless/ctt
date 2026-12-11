module Ctt::Attributes
  abstract struct UnionKind
    def type_json(json : JSON::Builder, node : Trees::Node) : Nil
      json.field "type", node.node_type.keyword
    end
  end
end
