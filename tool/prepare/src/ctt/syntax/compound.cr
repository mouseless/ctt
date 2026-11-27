module Ctt::Syntax
  struct Compound
    def root? : Bool
      simple_selectors.any?(Selectors::RootSelector)
    end

    def find(kind : T.class) : T? forall T
      simple_selectors.each { |simple_selector| return simple_selector if simple_selector.is_a?(T) }
    end
  end
end
