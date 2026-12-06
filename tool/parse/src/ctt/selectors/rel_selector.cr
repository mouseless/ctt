require "./simple_selector"
require "./attribute_reader"

module Ctt::Selectors
  struct RelSelector < SimpleSelector
    include AttributeReader

    NAME = "rel"

    getter? long : Bool

    def initialize(name : String, position : Position, @long : Bool = false)
      super(name, position)
    end

    def to_s(io : IO) : Nil
      return io << ':' << NAME << '(' << name << ')' if long?

      io << ".." << name
    end
  end
end
