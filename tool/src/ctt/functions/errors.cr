require "../transforming/errors"

module Ctt::Functions
  include ErrorMacros

  sheet_error AppendOnSingleError < Transforming::CallFailedError, field : String,
    message: "'append()' adds items to a list, and '#{field}' isn't one"

  # A call giving a hash entry's key something but text, `given` naming it.
  sheet_error KeyTypeError < Transforming::CallFailedError, call : String, given : String,
    message: "'#{call}' gives a key, which takes text, not #{given}"
  # A call giving a hash entry's key none, on a node lacking what it reads.
  sheet_error NoKeyError < Transforming::CallFailedError, call : String, node : Domain::Node, attribute : String,
    message: "'#{call}' gives no key on #{node.node_type.keyword} '#{node.shown_ref_id}', which has no '#{attribute}'"

  sheet_error RemoveOnSingleError < Transforming::CallFailedError, field : String,
    message: "'remove()' takes items out of a list, and '#{field}' isn't one"
end
