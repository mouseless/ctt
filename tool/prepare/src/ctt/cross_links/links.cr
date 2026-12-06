module Ctt::CrossLinks
  class Links
    getter referrers = {} of Int32 => Array(Trees::Node)

    def initialize(@node : Trees::Node)
    end
  end
end
