module Ctt::Transforming
  record RunState, tree : Domain::Tree, index : NodeIndex, trace : Trace,
    requested : Hash({Domain::Node, String}, Position), errors : Array(Error), earlier : Functions::Earlier
end
