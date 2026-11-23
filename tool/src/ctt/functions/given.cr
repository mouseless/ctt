module Ctt::Functions
  enum GivenShape
    Value
    List
    Hash
    Node
  end

  record Given, types : Array(String), shape : GivenShape = GivenShape::Value do
    def shown : String
      case shape
      in .list?          then "a list"
      in .hash?          then "a hash"
      in .value?, .node? then Domain::Naming.article(types.first)
      end
    end
  end
end
