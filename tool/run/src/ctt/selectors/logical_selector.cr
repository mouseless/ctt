module Ctt::Selectors
  abstract struct LogicalSelector
    def bound(context : Functions::Context) : SimpleSelector
      return self unless computed?

      copy = dup
      copy.selectors = selectors.map(&.bound(context))

      copy
    end
  end
end
