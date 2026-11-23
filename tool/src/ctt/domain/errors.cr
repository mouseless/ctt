require "../error"

module Ctt::Domain
  include ErrorMacros

  located_error ExternalRefError, ref : String, message: "'#{ref}' is outside this schema"

  abstract class InvalidTypeError < Error
    CODE = "invalid-type"
  end

  located_error IdTypeError < InvalidTypeError, node_type : String, field : String,
    message: "#{node_type}'s ID '#{field}' must be a string"
  located_error MarkOfNodeError < InvalidTypeError, field : String, node_type : String,
    message: "'#{field}' is a mark and takes a primitive or a literal, not #{Naming.article(node_type)}"
  located_error RefHashError < InvalidTypeError, field : String,
    message: "'#{field}' is a hash of refs, which only a list holds"

  abstract class UnbuiltError < Error
    CODE = "not-supported"
  end

  located_error UnbuiltTypeError < UnbuiltError, type : String, message: "'#{type}' is not supported yet"
  located_error UnknownRefNodeTypeError < Error, node_type : String, node_types : Array(String),
    message: Diagnostics::Hint.unknown_node_type(node_type, node_types) do
    CODE = Diagnostics::UnknownNameError::CODE
  end

  located_error UntypedMarksError < InvalidTypeError, field : String, collection : String,
    message: "'#{field}' is a #{collection} of marks and needs a type"
end
