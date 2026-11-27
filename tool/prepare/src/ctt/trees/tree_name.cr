module Ctt::Trees
  abstract struct TreeName
    struct Source < TreeName
      def id_key(settings : Config::Settings) : String
        settings.source_id
      end

      def to_s(io : IO) : Nil
        io << "source"
      end

      def holds?(attribute_type : Attributes::AttributeType) : Bool
        true
      end

      def rooted_without_tree? : Bool
        false
      end
    end

    struct Target < TreeName
      def id_key(settings : Config::Settings) : String
        settings.target_id
      end

      def to_s(io : IO) : Nil
        io << "target"
      end

      def holds?(attribute_type : Attributes::AttributeType) : Bool
        attribute_type.data_type? || attribute_type.node_type?
      end

      def rooted_without_tree? : Bool
        true
      end
    end

    def self.of(name : Syntax::TreeName) : TreeName
      case name
      in Syntax::TreeName::Source then Source.new
      in Syntax::TreeName::Target then Target.new
      end
    end

    abstract def id_key(settings : Config::Settings) : String
    abstract def to_s(io : IO) : Nil
    abstract def holds?(attribute_type : Attributes::AttributeType) : Bool
    abstract def rooted_without_tree? : Bool
  end
end
