require "../diagnostics/errors"

module Ctt::Imports
  include ErrorMacros

  sheet_error MissingSchemaError, tree : Trees::TreeName, message: "the #{tree} tree has no schema"
  sheet_error MissingWildcardError, index : String, pattern : String, count : Int32,
    message: "'match(#{index})' names wildcard #{index}, but '#{pattern}' has #{count}"
end
