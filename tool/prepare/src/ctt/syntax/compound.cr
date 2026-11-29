module Ctt::Syntax
  struct Compound
    def root? : Bool
      simple_selectors.any?(Selectors::RootSelector)
    end

    def find(kind : T.class) : T? forall T
      simple_selectors.each do |simple_selector|
        next if simple_selector.is_a?(Selectors::TypeSelector) && simple_selector.pseudo?

        return simple_selector if simple_selector.is_a?(T)
      end
    end
  end
end
