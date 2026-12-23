require "./is_selector"

module Ctt::Selectors
  struct PositionSelector < SimpleSelector
    FIRST    = "first-child"
    LAST     = "last-child"
    ONLY     = "only-child"
    NTH      = "nth-child"
    NTH_LAST = "nth-last-child"
    OF       = "of"

    NAMES   = {FIRST, LAST, ONLY}
    COUNTED = {NTH, NTH_LAST}

    getter nth : Int32?
    getter nth_last : Int32?
    getter of : IsSelector?

    def self.named(name : String, position : Position) : PositionSelector
      case name
      when FIRST then new(name, position, nth: 1)
      when LAST  then new(name, position, nth_last: 1)
      else            new(name, position, nth: 1, nth_last: 1)
      end
    end

    def self.counted(
      name : String,
      position : Position,
      count : Int32,
      selectors : Array(Syntax::Selector)?,
    ) : PositionSelector
      of = selectors.try { |listed| IsSelector.new(position, listed) }

      name == NTH ? new(name, position, nth: count, of: of) : new(name, position, nth_last: count, of: of)
    end

    def initialize(
      name : String,
      position : Position,
      @nth : Int32? = nil,
      @nth_last : Int32? = nil,
      @of : IsSelector? = nil,
    )
      super(name, position)
    end

    def targeted : PositionSelector
      PositionSelector.new(name, position, nth, nth_last, of.try(&.targeted.as(IsSelector)))
    end

    def bare_type : TypeSelector?
      of.try(&.selectors.compact_map(&.compounds.last.find(TypeSelector)).find { |type| !type.pseudo? })
    end

    def at?(at : Int32, size : Int32) : Bool
      nth.try { |count| return false unless at + 1 == count }
      nth_last.try { |count| return false unless size - at == count }

      true
    end

    def to_s(io : IO) : Nil
      io << ':' << name
      return unless name.in?(COUNTED)

      io << '(' << (nth || nth_last)
      of.try { |counted| io << ' ' << OF << ' ' << counted.selectors.join(", ", &.text) }
      io << ')'
    end
  end
end
