module Ctt::Transforming
  record RunState, tree : Domain::Tree, index : NodeIndex, trace : Trace,
    requested : Hash({Domain::Node, String}, Position), errors : Array(Error), earlier : Functions::Earlier,
    config : Hash(String, JSON::Any) = {} of String => JSON::Any do
    def context(node : Domain::Node, ampersand : Domain::Node = node) : Functions::Context
      Functions::Context.new(node, ampersand, earlier, tree.root_node, index, config: config)
    end
  end
end
