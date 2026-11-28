module Ctt::Trees
  abstract struct TreeName
    struct Source
      def tree(of : TreeContainer) : Tree
        of.source
      end

      def inspectable? : Bool
        true
      end

      def match_node_of(node : Node) : Node?
        node
      end

      def inspected_as(map : Bool) : String?
        Transforming::Result::RULE_KIND_SOURCE
      end
    end

    struct Target
      def tree(of : TreeContainer) : Tree
        of.target
      end

      def inspectable? : Bool
        false
      end

      def match_node_of(node : Node) : Node?
        node.attachment.try(&.anchor)
      end

      def inspected_as(map : Bool) : String?
        Transforming::Result::RULE_KIND_MAP if map
      end
    end

    def self.all : Array(TreeName)
      [Source.new, Target.new] of TreeName
    end

    abstract def tree(of : TreeContainer) : Tree
    abstract def inspectable? : Bool
    abstract def match_node_of(node : Node) : Node?
    abstract def inspected_as(map : Bool) : String?
  end
end
