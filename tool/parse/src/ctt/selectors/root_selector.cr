require "./simple_selector"

module Ctt::Selectors
  struct RootSelector < SimpleSelector
    NAME = "root"

    def to_s(io : IO) : Nil
      io << ':' if name == NAME
      io << name
    end
  end
end
