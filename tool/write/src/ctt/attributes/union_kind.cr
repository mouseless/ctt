module Ctt::Attributes
  abstract struct UnionKind
    struct Mixed < UnionKind
      def type_json(json : JSON::Builder, node : Trees::Node) : Nil
        json.field "type", node.node_type.keyword
      end
    end

    def type_json(json : JSON::Builder, node : Trees::Node) : Nil
    end
  end
end
