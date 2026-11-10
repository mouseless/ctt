require "../error"

module Bake::Domain
  include ErrorMacros

  # Errors in the tree or schema's data; loading turns them into
  # diagnostics on the file they came from.
  plain_error AmbiguousReferenceError, ArgumentError, id : String, count : Int32,
    message: "'#{id}' names #{count} members"
  plain_error UnknownRefKindError, ArgumentError, kind : String, message: "x-ref '#{kind}' names no kind"

  # A `$ref` pointing outside its schema's document, at the file.
  located_error ExternalRefError, ref : String, message: "'#{ref}' is outside this schema"
  # A type the language refuses: an ID that isn't a string.
  located_error InvalidTypeError, kind : String, field : String, message: "#{kind}'s ID '#{field}' must be a string"
end
