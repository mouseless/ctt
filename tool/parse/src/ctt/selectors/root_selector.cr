require "./simple_selector"

module Ctt::Selectors
  struct RootSelector < SimpleSelector
    NAME = "root"

    def pasted_type_name : String?
      name if name == Schemas::Schema::ROOT_NAME
    end

    def to_s(io : IO) : Nil
      io << ':' if name.in?(NAME, ScopeSelector::NAME)
      io << name
    end
  end
end
