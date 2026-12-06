require "../declarations/attribute_declaration"

module Ctt::CrossLinks
  struct RefDeclaration < Declarations::AttributeDeclaration
    TYPE     = "ref"
    RELATION = "relation"
  end
end
