require "./simple_selector"

module Ctt::Selectors
  abstract struct LogicalSelector < SimpleSelector
    getter selectors : Array(Syntax::Selector)
    protected setter selectors : Array(Syntax::Selector)

    def initialize(name : String, position : Position, @selectors : Array(Syntax::Selector))
      super(name, position)
    end

    abstract def paths? : Bool

    def computed? : Bool
      selectors.any?(&.computed?)
    end

    def scoped : LogicalSelector
      copy = dup
      copy.selectors = selectors.map(&.scoped)

      copy
    end

    def to_s(io : IO) : Nil
      io << ':' << name << '('
      selectors.join(io, ", ") { |selector, joined| joined << selector.text }
      io << ')'
    end
  end
end
