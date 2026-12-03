require "../declarations/attribute_declaration"

module Ctt::Extensions
  struct ChildNodeDeclaration < Declarations::AttributeDeclaration
    def self.key_of(entry : Syntax::Value) : Syntax::Value?
      entry.kind.text? || Functions.reading?(entry) ? entry : entry.key
    end

    def self.key_of(entry : Declarations::Value) : Declarations::Value?
      entry.kind.text? || entry.reading ? entry : entry.key
    end
  end
end
