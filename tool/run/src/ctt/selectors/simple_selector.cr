module Ctt::Selectors
  abstract struct SimpleSelector
    abstract def matches?(node : Trees::Node) : Bool
    abstract def failure(node : Trees::Node) : Miss
  end
end
