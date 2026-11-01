require "../error"

module Bake::Domain
  include ErrorMacros

  # Errors in the model or metamodel's data; loading turns them into
  # diagnostics on the file they came from.
  plain_error AmbiguousReferenceError, ArgumentError, id : String, count : Int32, message: "'#{id}' names #{count} members"
  plain_error OutsideRefError, ArgumentError, ref : String, message: "'#{ref}' is outside the metamodel, which is not supported yet"
  plain_error UnknownRefKindError, ArgumentError, kind : String, message: "x-ref '#{kind}' names no kind"
  plain_error UnnamedMemberError, ArgumentError, kind : String, message: "every #{kind} needs a name"
end
