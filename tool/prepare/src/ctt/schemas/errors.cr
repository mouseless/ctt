require "../diagnostics/errors"

module Ctt::Schemas
  include ErrorMacros

  abstract class InvalidTypeError < Error
    CODE = "invalid-type"
  end

  located_error ExternalRefError, ref : String, message: "'#{ref}' is outside this schema"
  located_error IdTypeError < InvalidTypeError, node_type : String, attribute : String,
    message: "#{node_type}'s ID '#{attribute}' must be a string"
  located_error MarkOfNodeError < InvalidTypeError, attribute : String, node_type : String,
    message: "'#{attribute}' is a mark and takes a primitive or a literal, " \
             "not #{node_type.naming.article}"
  located_error RefHashError < InvalidTypeError, attribute : String,
    message: "'#{attribute}' is a hash of refs, which only a list holds"
  located_error SourceOnlyAttributeError, attribute : String, kind : Attributes::AttributeType,
    message: "'#{attribute}' is #{SourceOnlyAttributeError.shown(kind)}, which only the source holds" do
    def self.shown(kind : Attributes::AttributeType) : String
      case kind
      in .data_type? then "data"
      in .mark?      then "a mark"
      in .node_type? then "a child node"
      in .ref?       then "a reference"
      end
    end
  end

  located_error UnbuiltTypeError < Diagnostics::UnbuiltError, type : String, message: "'#{type}' is not supported yet"
  sheet_error UnknownNodeTypeError < Diagnostics::UnknownNameError, node_type : String, node_types : Enumerable(String),
    message: node_type.naming.unknown_node_type(node_types.to_a)
  located_error UnknownFileTypeError < Error, type : String, types : Enumerable(String),
    message: "unknown type '#{type}'#{type.naming.hint(types)}" do
    CODE = Diagnostics::UnknownNameError::CODE
  end
  located_error UnknownRefNodeTypeError < Error, node_type : String, node_types : Array(String),
    message: node_type.naming.unknown_node_type(node_types) do
    CODE = Diagnostics::UnknownNameError::CODE
  end

  sheet_error UnknownTypeError < Diagnostics::UnknownNameError, type : String, types : Enumerable(String),
    message: "unknown type '#{type}'#{type.naming.hint(types)}"
  located_error UntypedMarksError < InvalidTypeError, attribute : String, collection : String,
    message: "'#{attribute}' is a #{collection} of marks and needs a type"
end
