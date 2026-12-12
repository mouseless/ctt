module Ctt::Selectors
  struct AnySourceSelector
    def matches?(node : Trees::Node) : Bool
      true
    end

    def failure(node : Trees::Node) : Miss
      sourceless
    end
  end
end
