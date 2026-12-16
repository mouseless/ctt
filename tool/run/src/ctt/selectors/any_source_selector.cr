module Ctt::Selectors
  struct AnySourceSelector
    def matches?(node : Trees::Node) : Bool
      true
    end
  end
end
