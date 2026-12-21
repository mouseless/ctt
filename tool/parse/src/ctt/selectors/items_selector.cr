require "./simple_selector"

module Ctt::Selectors
  abstract struct ItemsSelector < SimpleSelector
    @list : Box(Syntax::Value)
    getter simple_selectors : Array(SimpleSelector)
    protected setter simple_selectors : Array(SimpleSelector)

    NAMES = {
      SomeSelector::NAME => ->(position : Position, list : Syntax::Value, simple_selectors : Array(SimpleSelector)) do
        SomeSelector.new(position, list, simple_selectors).as(ItemsSelector)
      end,
      EverySelector::NAME => ->(position : Position, list : Syntax::Value, simple_selectors : Array(SimpleSelector)) do
        EverySelector.new(position, list, simple_selectors).as(ItemsSelector)
      end,
    }

    def initialize(name : String, position : Position, list : Syntax::Value, @simple_selectors : Array(SimpleSelector))
      super(name, position)
      @list = Box.new(list)
    end

    def list : Syntax::Value
      @list.object
    end

    def computed? : Bool
      true
    end

    def mapped(& : SimpleSelector -> SimpleSelector) : ItemsSelector
      copy = dup
      copy.simple_selectors = simple_selectors.map { |simple_selector| yield(simple_selector).as(SimpleSelector) }

      copy
    end

    def scoped : ItemsSelector
      copy = dup
      copy.simple_selectors = Syntax::Compound.new(simple_selectors, position).at_top.simple_selectors

      copy
    end

    def to_s(io : IO) : Nil
      io << ':' << name << '(' << list << ", "
      simple_selectors.each { |simple_selector| io << simple_selector }
      io << ')'
    end
  end

  struct SomeSelector < ItemsSelector
    NAME = "some"

    def initialize(position : Position, list : Syntax::Value, simple_selectors : Array(SimpleSelector))
      super(NAME, position, list, simple_selectors)
    end
  end

  struct EverySelector < ItemsSelector
    NAME = "every"

    def initialize(position : Position, list : Syntax::Value, simple_selectors : Array(SimpleSelector))
      super(NAME, position, list, simple_selectors)
    end
  end
end
