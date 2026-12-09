module Ctt::Trees
  abstract struct TreeName
    struct Source
      def tree(of : TreeContainer) : Tree
        of.source
      end

      def match_node_of(node : Node) : Node?
        node
      end

      def rule_kind : String
        Transforming::Result::RULE_KIND_SOURCE
      end
    end

    struct Target
      def missing(at : Position | String, node : Node, attribute : Attributes::Attribute, by_rule : Bool) : Error
        attribute.union.try(&.kind.unbuilt(at, node, attribute)) || super
      end

      def tree(of : TreeContainer) : Tree
        of.target
      end

      def match_node_of(node : Node) : Node?
        node.attachment.try { |attachment| attachment.anchor unless attachment.value }
      end

      def rule_kind : String
        Transforming::Result::RULE_KIND_TARGET
      end
    end

    def missing(at : Position | String, node : Node, attribute : Attributes::Attribute, by_rule : Bool) : Error
      Attributes::RequiredMissingError.new(at, node, attribute.key.naming.kebab, by_rule: by_rule)
    end

    def self.all : Array(TreeName)
      [Source.new, Target.new] of TreeName
    end

    abstract def tree(of : TreeContainer) : Tree
    abstract def match_node_of(node : Node) : Node?
    abstract def rule_kind : String
  end
end
