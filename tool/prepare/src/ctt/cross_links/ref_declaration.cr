require "../declarations/attribute_declaration"

module Ctt::CrossLinks
  class RefDeclaration < Declarations::AttributeDeclaration
    TYPE     = "ref"
    RELATION = "relation"
  end
end
