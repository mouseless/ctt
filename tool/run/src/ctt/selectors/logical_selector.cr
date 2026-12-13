module Ctt::Selectors
  abstract struct LogicalSelector
    def bound(context : Functions::Context) : SimpleSelector
      return self unless computed?

      copy = dup
      copy.selectors = selectors.map(&.bound(context))

      copy
    end

    def match_node(node : Trees::Node) : Trees::Node?
      target? ? node : super
    end

    private def listed : String
      target? ? "paths" : "selectors"
    end
  end
end
