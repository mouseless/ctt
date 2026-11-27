require "./simple_selector"

module Ctt::Selectors
  struct ItemSelector < SimpleSelector
    def initialize(position : Position)
      super("", position)
    end

    def to_s(io : IO) : Nil
    end
  end
end
