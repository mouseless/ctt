module Ctt::Attributes
  record AttributeDeclaration,
    name : String,
    types : Array(String),
    required_at : Position? = nil,
    default : JSON::Any? = nil,
    mark : Bool = false,
    node : String? = nil,
    list : Bool = false,
    items : Array(String)? = nil,
    ref : String? = nil,
    hash : Bool = false,
    exact : Bool = false
end
