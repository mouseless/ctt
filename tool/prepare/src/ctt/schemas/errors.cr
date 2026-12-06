require "../diagnostics/errors"

module Ctt::Schemas
  include ErrorMacros

  abstract class InvalidTypeError < Error
    CODE = "invalid-type"
  end

  located_error PropertyShapeError < InvalidTypeError, node_type : String, attribute : String,
    message: "#{node_type}'s property '#{attribute}' must be an object"
  located_error SchemaRootError < InvalidTypeError, message: "a schema file's root must be an object"
  located_error IdTypeError < InvalidTypeError, node_type : String, attribute : String,
    message: "#{node_type}'s ID '#{attribute}' must be a string"
  located_error MarkOfNodeError < InvalidTypeError, attribute : String, node_type : String,
    message: "'#{attribute}' is a mark and takes a primitive or a literal, " \
             "not #{node_type.naming.article}"
  located_error RefHashError < InvalidTypeError, attribute : String, relation : Bool,
    message: "'#{attribute}' is a hash of #{relation ? "relations" : "refs"}, which only a list holds"

  abstract class RoleConflictError < Error
    CODE = "role-conflict"
  end

  located_error FarEndTypeError < RoleConflictError, attribute : String, shown : String, far_type : String,
    giver : String, owner : String,
    message: "'#{attribute}' is #{shown} on #{far_type}, and the #{giver} '#{attribute}' of #{owner} gives it"
  located_error SelfRoleError < RoleConflictError, role : String, node_type : String,
    message: "'#{role}' is both the relation and its role on #{node_type}"

  located_error SourceOnlyAttributeError, attribute : String, kind : Attributes::AttributeType, relation : Bool,
    message: "'#{attribute}' is #{SourceOnlyAttributeError.shown(kind, relation)}, which only the source holds" do
    def self.shown(kind : Attributes::AttributeType, relation : Bool) : String
      return "a relation" if relation

      case kind
      in .data_type? then "data"
      in .mark?      then "a mark"
      in .node_type? then "a child node"
      in .ref?       then "a reference"
      end
    end
  end

  located_error UnbuiltRefError < Diagnostics::UnbuiltError, ref : String, message: "'#{ref}' is not supported yet"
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
end
