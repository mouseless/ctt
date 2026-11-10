require "../error"

module Bake::Domain
  include ErrorMacros

  # Errors in the tree or schema's data; loading turns them into
  # diagnostics on the file they came from.
  plain_error AmbiguousReferenceError, ArgumentError, id : String, count : Int32,
    message: "'#{id}' names #{count} members"
  plain_error UnknownRefKindError, ArgumentError, kind : String, message: "x-ref '#{kind}' names no kind"
  plain_error UnnamedNodeError, ArgumentError, kind : String, message: "every #{kind} needs a name"

  # A `$ref` pointing outside its schema's document, at the file.
  located_error ExternalRefError, ref : String, message: "'#{ref}' is outside this schema"
end
