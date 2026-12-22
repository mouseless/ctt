require "../error"

module Ctt::Schemas
  include ErrorMacros

  abstract class InvalidTypeError < Error
    CODE = "invalid-type"
  end

  abstract class RoleConflictError < Error
    CODE = "role-conflict"
  end

  located_error AnyKeyShapeError < InvalidTypeError, attribute : String,
    message: "'#{attribute}' holds additionalProperties, which only an object takes"
  located_error ConstError < InvalidTypeError, attribute : String, value : String,
    message: "'#{attribute}' holds a const; write \"enum\": [#{value}]"
  located_error EmptyFamilyError, family : String, message: "family '#{family}' has no members"
  located_error EnumKeywordError < InvalidTypeError, attribute : String, name : String,
    message: "'#{attribute}' lists '#{name}', which a rule reads as #{name}; write it in backticks"
  located_error EnumNameTwiceError < InvalidTypeError, attribute : String, name : String,
    message: "'#{attribute}' lists '#{name}' twice"
  located_error EnumNotNameError < InvalidTypeError, attribute : String, value : String,
    message: "'#{attribute}' lists #{value}; an enum holds names"
  located_error ExternalRefError < InvalidTypeError, attribute : String, ref : String,
    message: "'#{attribute}' points into another file, '#{ref}'; define #{ExternalRefError.named(ref)} in this file" do
    def self.named(ref : String) : String
      ref.includes?('#') ? ref.split('/').last : "its type"
    end
  end
  located_error FamilyBelowTopError < InvalidTypeError, name : String,
    message: "'#{name}' holds oneOf below the top level; a family is a top-level $def"
  located_error FamilyBesideKeysError < InvalidTypeError, name : String,
    message: "'#{name}' holds oneOf beside other keys; a family's $def holds oneOf alone"
  located_error FamilyConflictError, name : String, family : Bool, declared : Position,
    message: "'#{name}' is #{FamilyConflictError.kind(family)}, declared #{FamilyConflictError.place(declared)}, " \
             "so it can't be #{FamilyConflictError.kind(!family)} too" do
    def self.kind(family : Bool) : String
      family ? "a family" : "a node type"
    end

    def self.place(declared : Position) : String
      found = declared.located
      found.line.zero? ? "in #{found.file}" : "at #{found}"
    end
  end
  sheet_error FamilyNamedError < Diagnostics::UnknownNameError, family : String,
    message: "unknown node type '#{family}'; '#{family}' is a family: name one of its members"
  located_error FamilyRefsError < InvalidTypeError, name : String,
    message: "'#{name}' holds oneOf of more than $refs; a family's oneOf holds $refs alone"
  located_error FarEndTypeError < RoleConflictError, attribute : String, shown : String, far_type : String,
    giver : String, owner : String,
    message: "'#{attribute}' is #{shown} on #{far_type}, and the #{giver} '#{attribute}' of #{owner} gives it"
  located_error IdTypeError < InvalidTypeError, node_type : String, attribute : String,
    message: "#{node_type}'s ID '#{attribute}' must be a string"
  located_error ItemsTupleError < InvalidTypeError, attribute : String,
    message: "'#{attribute}' holds items as a list, a tuple no list holds; give items one schema"
  located_error MarkNodeTypeError < InvalidTypeError, attribute : String, node_type : String, any : String,
    message: %('#{attribute}' holds "$type": "#{node_type}" beside a mark; only "#{any}" goes there)
  located_error MarkOfNodeError < InvalidTypeError, attribute : String, node_type : String,
    message: "'#{attribute}' is a mark and takes a primitive or a literal, " \
             "not #{node_type.naming.article}"
  located_error MarkTypedBothError < InvalidTypeError, attribute : String, any : String,
    message: %('#{attribute}' is a mark with "type" or "$type": "#{any}", not both)
  located_error NestedAnyOfError < InvalidTypeError, attribute : String,
    message: "'#{attribute}' holds anyOf inside anyOf; list its types in the first"
  located_error OppositeFarError < InvalidTypeError, attribute : String, far : String,
    message: "'#{attribute}' holds opposite() on a relation to #{far}; " \
             "opposite() takes a relation to a node type only"
  located_error PlusShapeError < InvalidTypeError, attribute : String,
    message: "'#{attribute}' holds an array in anyOf that isn't a plus list's; " \
             "put it last, its items the types before it"
  located_error PropertyOneOfError < InvalidTypeError, attribute : String,
    message: "'#{attribute}' holds oneOf; a property's union writes anyOf"
  located_error PropertyShapeError < InvalidTypeError, node_type : String, attribute : String,
    message: "#{node_type}'s property '#{attribute}' must be an object"
  located_error RefHashError < InvalidTypeError, attribute : String, relation : Bool,
    message: "'#{attribute}' is a hash of #{relation ? "relations" : "refs"}, which only a list holds"
  located_error SchemaRootError < InvalidTypeError, message: "a schema file's root must be an object"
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
  located_error TypeListShapeError < InvalidTypeError, attribute : String, type : String,
    message: "'#{attribute}' lists #{type} without all six types; only all six make JSON"
  located_error UnionAloneError < InvalidTypeError, attribute : String, type : String, beside : String,
    message: "'#{attribute}' holds #{type} beside #{beside}; #{type} stands alone, never in a union"
  located_error UnionCoveredError < InvalidTypeError, attribute : String, type : String, beside : String,
    message: "'#{attribute}' holds #{type} beside #{beside}, which #{type} takes already"
  located_error UnionCoversEnumError < InvalidTypeError, attribute : String, written : String = "enum()",
    message: "'#{attribute}' holds a second #{written}; its names go in the first"
  located_error UnionCoversError < InvalidTypeError, attribute : String, type : String,
    message: "'#{attribute}' already covers '#{type}'; simplify the union"
  located_error UnionCoversMemberError < InvalidTypeError, attribute : String, member : String, family : String,
    message: "'#{attribute}' already covers '#{member}', a member of '#{family}'; simplify the union"
  located_error UnionEnumNodeError < InvalidTypeError, attribute : String, name : String,
    message: "'#{attribute}' lists '#{name}', also a node type it holds"
  located_error UnionLiteralError < InvalidTypeError, attribute : String, literal : String, beside : String,
    written : String?,
    message: "'#{attribute}' holds #{literal} beside #{beside}; a literal is a default, and a union takes none" \
             "#{written.try { |name| "; write enum(#{name})" }}"
  located_error UnionMarkLiteralError < InvalidTypeError, attribute : String, mark : String, beside : String,
    primitive : String,
    message: "'#{attribute}' holds #{mark} beside #{beside}; a union's mark is typed, never a literal; " \
             "write mark(#{primitive})"
  located_error UnknownFileTypeError < Error, type : String, types : Enumerable(String),
    message: "unknown type '#{type}'#{type.naming.hint(types)}" do
    CODE = Diagnostics::UnknownNameError::CODE
  end
  sheet_error UnknownNodeTypeError < Diagnostics::UnknownNameError, node_type : String, node_types : Enumerable(String),
    families : Array(String) = [] of String, tip : String = "",
    message: node_type.naming.unknown_node_type(node_types.to_a, families) + tip
  located_error UnknownRefNodeTypeError < Error, node_type : String, node_types : Array(String),
    message: node_type.naming.unknown_node_type(node_types) do
    CODE = Diagnostics::UnknownNameError::CODE
  end
  sheet_error UnknownTypeError < Diagnostics::UnknownNameError, type : String, types : Enumerable(String),
    message: "unknown type '#{type}'#{type.naming.hint(types)}"
end
