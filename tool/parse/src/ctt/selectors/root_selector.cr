require "./simple_selector"

module Ctt::Selectors
  struct RootSelector < SimpleSelector
    NAME = "root"

    def to_s(io : IO) : Nil
      io << ':' if name.in?(NAME, ScopeSelector::NAME)
      io << name
    end
  end
end
