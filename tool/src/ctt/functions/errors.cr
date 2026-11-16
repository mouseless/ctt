require "../transforming/errors"

module Ctt::Functions
  include ErrorMacros

  sheet_error AppendOnSingleError < Transforming::CallFailedError, field : String,
    message: "'append()' adds items to a list, and '#{field}' isn't one"

  sheet_error RemoveOnSingleError < Transforming::CallFailedError, field : String,
    message: "'remove()' takes items out of a list, and '#{field}' isn't one"
end
