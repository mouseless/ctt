module Ctt::Domain
  # An attribute a schema block declares. `required_at` is where a required
  # one is declared, and `default` fills a node lacking it. `node` names the
  # node type of a child node, one or, with `list`, a list of them; `hash`
  # makes a collection a hash; `exact` keeps a name in backticks as written.
  record AttributeDeclaration, name : String, types : Array(String), required_at : Position? = nil,
    default : JSON::Any? = nil, mark : Bool = false, node : String? = nil, list : Bool = false,
    items : Array(String)? = nil, ref : String? = nil, hash : Bool = false, exact : Bool = false
end
