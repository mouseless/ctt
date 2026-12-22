module Ctt::Trees
  abstract struct TreeName
    struct Source
      def read(of : TreeContainer) : Tree?
        nil
      end
    end

    struct Target
      def read(of : TreeContainer) : Tree?
        of.source
      end
    end

    abstract def read(of : TreeContainer) : Tree?

    def self.parse?(text : String) : TreeName?
      Syntax::TreeName.parse?(text).try { |name| of(name) }
    end
  end
end
