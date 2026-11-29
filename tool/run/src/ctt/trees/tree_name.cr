module Ctt::Trees
  abstract struct TreeName
    struct Source
      def tree(of : TreeContainer) : Tree
        of.source
      end

      def match_node_of(node : Node) : Node?
        node
      end

      def inspected_as(map : Bool) : String
        Transforming::Result::RULE_KIND_SOURCE
      end
    end

    struct Target
      def tree(of : TreeContainer) : Tree
        of.target
      end

      def match_node_of(node : Node) : Node?
        node.attachment.try { |attachment| attachment.anchor unless attachment.value }
      end

      def inspected_as(map : Bool) : String
        map ? Transforming::Result::RULE_KIND_MAP : Transforming::Result::RULE_KIND_TARGET
      end
    end

    def self.all : Array(TreeName)
      [Source.new, Target.new] of TreeName
    end

    abstract def tree(of : TreeContainer) : Tree
    abstract def match_node_of(node : Node) : Node?
    abstract def inspected_as(map : Bool) : String
  end
end
