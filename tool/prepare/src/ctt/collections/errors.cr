require "../attributes/errors"
require "../diagnostics/errors"

module Ctt::Collections
  include ErrorMacros

  located_error EntriesExpectedError < Attributes::TypeMismatchError, attribute : String, given : String,
    message: "'#{attribute}' takes #{Attributes::TypeMismatchError::HASH_ENTRIES}, not #{given}"
end
