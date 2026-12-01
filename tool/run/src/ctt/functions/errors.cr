module Ctt::Functions
  sheet_error KeyTypeError < CallFailedError, call : String, given : String,
    message: "'#{call}' gives a key, which takes text, not #{given}"
  sheet_error NoKeyError < CallFailedError, call : String, node : Trees::Node, attribute : String,
    message: "'#{call}' gives no key on #{node.node_type.keyword} '#{node.shown_ref_id}', which has no '#{attribute}'"
  sheet_error UnrootedSelectError < CallFailedError, node : Trees::Node,
    message: "'select()' can't start on #{node.node_type.keyword} '#{node.shown_ref_id}', " \
             "a loaded node with no source; start it at :root"
end
