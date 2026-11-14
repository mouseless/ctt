require "../transforming/errors"

module Ctt::Functions
  include ErrorMacros

  # `exclude()` on an attribute that isn't a list.
  sheet_error ExcludeOnSingleError < Transforming::CallFailedError, field : String,
    message: "'exclude()' takes items out of a list, and '#{field}' isn't one"
end
