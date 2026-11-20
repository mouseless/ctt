module Ctt::Functions
  # What a value function gives, as a check holds it against an attribute.
  enum GivenShape
    Value
    List
    Hash
    # `types` holds its node type's keyword.
    Node
  end

  record Given, types : Array(String), shape : GivenShape = GivenShape::Value do
    # As a message names it: "a hash", "a string".
    def shown : String
      case shape
      in .list?          then "a list"
      in .hash?          then "a hash"
      in .value?, .node? then Domain::Naming.article(types.first)
      end
    end
  end
end
