require "./simple_selector"

module Ctt::Selectors
  abstract struct LogicalSelector < SimpleSelector
    getter selectors : Array(Syntax::Selector)
    protected setter selectors : Array(Syntax::Selector)

    SOURCE_PREFIX = "source-"

    getter? target : Bool = false
    protected setter target : Bool
    getter? sourced : Bool

    def initialize(name : String, position : Position, @selectors : Array(Syntax::Selector), @sourced : Bool = false)
      super(name, position)
    end

    abstract def paths? : Bool

    def plain_name : String
      name.lchop(SOURCE_PREFIX)
    end

    def targeted : LogicalSelector
      copy = dup
      copy.target = true

      copy
    end

    def computed? : Bool
      selectors.any?(&.computed?)
    end

    def scoped : LogicalSelector
      mapped(&.scoped)
    end

    def mapped(& : Syntax::Selector -> Syntax::Selector) : LogicalSelector
      copy = dup
      copy.selectors = selectors.map { |selector| yield selector }

      copy
    end

    def to_s(io : IO) : Nil
      io << ':' << name << '('
      selectors.join(io, ", ") { |selector, joined| joined << selector.text }
      io << ')'
    end
  end
end
