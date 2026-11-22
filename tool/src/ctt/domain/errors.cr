require "../error"

module Ctt::Domain
  include ErrorMacros

  # A `$ref` pointing outside its schema's document, at the file.
  located_error ExternalRefError, ref : String, message: "'#{ref}' is outside this schema"

  # A type the language refuses; the base of every error with this code.
  abstract class InvalidTypeError < Error
    CODE = "invalid-type"
  end

  located_error IdTypeError < InvalidTypeError, node_type : String, field : String,
    message: "#{node_type}'s ID '#{field}' must be a string"
  # A mark of a node type, `mark(child)`, where a mark holds a primitive.
  located_error MarkOfNodeError < InvalidTypeError, field : String, node_type : String,
    message: "'#{field}' is a mark and takes a primitive or a literal, not #{Naming.article(node_type)}"
  # A hash of refs, where a list of them is keyed by ref ID already.
  located_error RefHashError < InvalidTypeError, field : String,
    message: "'#{field}' is a hash of refs, which only a list holds"

  # A schema file's `$` type but `$Mark`, `$Any` and the like, at the file:
  # not supported yet, as a sheet's unbuilt parts are.
  abstract class UnbuiltError < Error
    CODE = "not-supported"
  end

  located_error UnbuiltTypeError < UnbuiltError, type : String, message: "'#{type}' is not supported yet"
  # A schema file's ref to a node type it lacks, at the file.
  located_error UnknownRefNodeTypeError < Error, node_type : String, node_types : Array(String),
    message: Diagnostics::Hint.unknown_node_type(node_type, node_types) do
    CODE = Diagnostics::UnknownNameError::CODE
  end

  # A list or hash of marks with no type, which could only hold `true`.
  located_error UntypedMarksError < InvalidTypeError, field : String, collection : String,
    message: "'#{field}' is a #{collection} of marks and needs a type"
end
