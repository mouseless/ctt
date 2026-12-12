require "./simple_selector"

module Ctt::Selectors
  struct TypeSelector < SimpleSelector
    getter? pseudo : Bool
    getter? long : Bool

    def initialize(
      name : String, position : Position,
      @pseudo : Bool = false,
      @long : Bool = false,
    )
      super(name, position)
    end

    def node_type_name : String?
      name unless pseudo?
    end

    def source_type_name : String?
      name if pseudo?
    end

    def source? : Bool
      pseudo?
    end

    def family_selector : MemberSelector
      pseudo? ? SourceFamilySelector.new(name, position) : FamilySelector.new(name, position)
    end

    def to_s(io : IO) : Nil
      return io << ":" << Parsing::SubtypeSelectorParser::SOURCE_TYPE << '(' << name << ')' if long?

      io << ':' if pseudo?
      io << name
    end
  end
end
