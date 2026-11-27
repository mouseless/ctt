require "./simple_selector"

module Ctt::Selectors
  struct IdSelector < SimpleSelector
    def self.text(name : String, exact : Bool) : String
      exact ? "#`#{name}`" : "##{name}"
    end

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
      io << IdSelector.text(name, exact?)
    end
  end
end
