module Ctt::Selectors
  struct ScopeSelector
    getter node : Trees::Node? = nil

    protected setter node : Trees::Node?

    def bound(context : Functions::Context) : SimpleSelector
      return self unless context.selecting

      copy = dup
      copy.node = context.node

      copy
    end

    def from(node : Trees::Node) : ScopeSelector
      copy = dup
      copy.node = node

      copy
    end

    def matches?(node : Trees::Node) : Bool
      @node.try(&.same?(node)) || false
    end

    def failure(node : Trees::Node) : Miss
      Miss.new.text("expected ").value(to_s).text(" but it is another node")
    end
  end
end
