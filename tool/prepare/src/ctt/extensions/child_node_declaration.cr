require "../declarations/attribute_declaration"

module Ctt::Extensions
  struct ChildNodeDeclaration < Declarations::AttributeDeclaration
    getter given_items : Set(Int32)

    def self.key_of(entry : Syntax::Value) : Syntax::Value?
      entry.kind.text? || Functions.reading?(entry) ? entry : entry.key
    end

    def self.key_of(entry : Declarations::Value) : Declarations::Value?
      entry.kind.text? || entry.reading ? entry : entry.key
    end

    def initialize(@given_items : Set(Int32) = Set(Int32).new, **fields)
      super(**fields)
    end
  end
end
