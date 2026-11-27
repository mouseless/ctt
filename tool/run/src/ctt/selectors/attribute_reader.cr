module Ctt::Selectors
  module AttributeReader
    abstract def tested(miss : Miss, held : String, node : Trees::Node) : Miss
  end
end
