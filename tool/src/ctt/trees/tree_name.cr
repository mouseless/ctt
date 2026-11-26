module Ctt::Trees
  abstract struct TreeName
    struct Source < TreeName
      def tree(of : TreeContainer) : Tree
        of.source
      end

      def id_key(settings : Config::Settings) : String
        settings.source_id
      end

      def to_s(io : IO) : Nil
        io << "source"
      end

      def inspectable? : Bool
        true
      end

      def holds?(attribute_type : Attributes::AttributeType) : Bool
        true
      end
    end

    struct Target < TreeName
      def tree(of : TreeContainer) : Tree
        of.target
      end

      def id_key(settings : Config::Settings) : String
        settings.target_id
      end

      def to_s(io : IO) : Nil
        io << "target"
      end

      def inspectable? : Bool
        false
      end

      def holds?(attribute_type : Attributes::AttributeType) : Bool
        attribute_type.data_type? || attribute_type.node_type?
      end
    end

    def self.of(name : Syntax::TreeName) : TreeName
      case name
      in Syntax::TreeName::Source then Source.new
      in Syntax::TreeName::Target then Target.new
      end
    end

    def self.all : Array(TreeName)
      [Source.new, Target.new] of TreeName
    end

    def self.parse?(text : String) : TreeName?
      Syntax::TreeName.parse?(text).try { |name| of(name) }
    end

    abstract def tree(of : TreeContainer) : Tree
    abstract def id_key(settings : Config::Settings) : String
    abstract def to_s(io : IO) : Nil
    abstract def inspectable? : Bool
    abstract def holds?(attribute_type : Attributes::AttributeType) : Bool
  end
end
