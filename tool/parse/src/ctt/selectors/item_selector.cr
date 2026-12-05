require "./simple_selector"

module Ctt::Selectors
  struct ItemSelector < SimpleSelector
    getter default : Bool

    def initialize(position : Position, @default : Bool = false)
      super("", position)
    end

    def to_s(io : IO) : Nil
    end
  end
end
