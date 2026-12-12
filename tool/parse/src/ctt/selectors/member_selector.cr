require "./simple_selector"

module Ctt::Selectors
  abstract struct MemberSelector < SimpleSelector
    MARK = "*"

    getter? long : Bool

    def initialize(name : String, position : Position, @long : Bool = false)
      super(name, position)
    end

    abstract def kind : String
    abstract def other_tree : String
    abstract def counterpart : MemberSelector
    abstract def type_selector : TypeSelector

    private abstract def long_name : String
    private abstract def short_mark : String

    def to_s(io : IO) : Nil
      return io << ':' << long_name << '(' << name << ')' if long?

      io << short_mark << name
    end
  end
end
