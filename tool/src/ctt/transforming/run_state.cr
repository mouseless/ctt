module Ctt::Transforming
  # What a program's steps share as it runs: the tree and its index, the
  # trace, what `auto` asked for, the rules' errors, and what the running
  # rule's own writes replaced.
  record RunState, tree : Domain::Tree, index : NodeIndex, trace : Trace,
    requested : Hash({Domain::Node, String}, Position), errors : Array(Error), earlier : Functions::Earlier
end
