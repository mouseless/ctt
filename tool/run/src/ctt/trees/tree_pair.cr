require "./tree_container"

module Ctt::Trees
  module TreePair
    include TreeContainer

    getter source : Tree
    getter target : Tree
  end
end
