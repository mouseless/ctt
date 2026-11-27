require "./simple_selector"

module Ctt::Selectors
  struct IdSelector < SimpleSelector
    getter? exact : Bool
    getter? prefix : Bool

    def initialize(
      name : String, position : Position,
      @exact : Bool = false,
    )
      super(name, position)
      @prefix = Trees::Id.prefix?(name)
    end

    def to_s(io : IO) : Nil
      return io << "#`" << name << '`' if exact?

      io << '#' << name
    end
  end
end
