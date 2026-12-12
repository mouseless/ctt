require "./simple_selector"

module Ctt::Selectors
  struct AnySourceSelector < SimpleSelector
    NAME = "*"

    getter? long : Bool

    def initialize(position : Position, @long : Bool = false)
      super(NAME, position)
    end

    def source? : Bool
      true
    end

    def to_s(io : IO) : Nil
      return io << ':' << Parsing::SubtypeSelectorParser::SOURCE_TYPE << '(' << name << ')' if long?

      io << ':' << name
    end
  end
end
