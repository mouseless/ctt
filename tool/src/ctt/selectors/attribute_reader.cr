module Ctt::Selectors
  module AttributeReader
    abstract def tested(miss : Miss, held : String, node : Domain::Node) : Miss
  end
end
