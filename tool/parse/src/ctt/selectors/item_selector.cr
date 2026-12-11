require "./simple_selector"

module Ctt::Selectors
  struct ItemSelector < SimpleSelector
    getter default : Bool
    getter type : String?

    def initialize(position : Position, @default : Bool = false, @type : String? = nil)
      super("", position)
    end

    def to_s(io : IO) : Nil
    end
  end
end
