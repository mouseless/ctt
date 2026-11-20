module Ctt::Selectors
  # A simple selector reading one of its node's attributes, `name`: `.x`,
  # `[x ...]` or `.x(...)`, each checked against the node type's attributes.
  module AttributeReader
    # What it tested on the node an owner's attribute `held` reaches.
    abstract def tested(miss : Miss, held : String, node : Domain::Node) : Miss
  end
end
