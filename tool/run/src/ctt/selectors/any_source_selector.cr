module Ctt::Selectors
  class AnySourceSelector
    def matches?(node : Trees::Node) : Bool
      true
    end
  end
end
