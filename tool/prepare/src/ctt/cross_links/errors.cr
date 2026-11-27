require "../diagnostics/errors"

module Ctt::CrossLinks
  include ErrorMacros

  located_error WrongNodeTypeError, attribute : String, node_type : String, node : Trees::Node,
    message: "'#{attribute}' takes #{node_type.naming.article}, " \
             "not #{node.node_type.keyword} '#{node.shown_ref_id}'"
end
