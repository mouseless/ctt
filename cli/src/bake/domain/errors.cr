require "../error"

module Bake::Domain
  include ErrorMacros

  # A ref naming several nodes, at the tree that names it.
  located_error AmbiguousRefError, id : String, count : Int32, node_type : String, field : String,
    message: "'#{id}' names #{count} #{node_type}s, so '#{field}' can't point at one"

  # A `$ref` pointing outside its schema's document, at the file.
  located_error ExternalRefError, ref : String, message: "'#{ref}' is outside this schema"

  # A type the language refuses; the base of every error with this code.
  abstract class InvalidTypeError < Error
    CODE = "invalid-type"
  end

  # An ID declared as anything but a string.
  located_error IdTypeError < InvalidTypeError, node_type : String, field : String,
    message: "#{node_type}'s ID '#{field}' must be a string"
  # A mark of a node type, `mark(child)`, where a mark holds a primitive.
  located_error MarkOfNodeError < InvalidTypeError, field : String, node_type : String,
    message: "'#{field}' is a mark and takes a primitive or a literal, not #{Naming.article(node_type)}"

  # A schema file's `$` type but `$Mark`, `$Any` and the like, at the file:
  # not supported yet, as a sheet's unbuilt parts are.
  abstract class UnbuiltError < Error
    CODE = "not-supported"
  end

  located_error UnbuiltTypeError < UnbuiltError, type : String, message: "'#{type}' is not supported yet"
  # A list of marks with no type, which could only hold `true`.
  # A schema file's ref to a node type it lacks, at the file.
  located_error UnknownRefNodeTypeError < Error, node_type : String, node_types : Array(String),
    message: Diagnostics::Hint.unknown_node_type(node_type, node_types) do
    CODE = Diagnostics::UnknownNameError::CODE
  end
  located_error UntypedMarkListError < InvalidTypeError, field : String,
    message: "'#{field}' is a list of marks and needs a type"
end
