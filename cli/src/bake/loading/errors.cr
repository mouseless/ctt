require "../diagnostics/errors"

module Bake::Loading
  include ErrorMacros

  # A path naming no file; a bare one was looked up in the search paths.
  sheet_error MissingFileError, path : String, searched : Bool = false,
    message: "no file '#{path}'#{" in the search paths" if searched}",
    hint: (Diagnostics::AddSearchPath.new if searched)

  sheet_error MissingSchemaError, message: "the source tree has no schema"
  sheet_error MissingSourceFileError, kind : String, message: "no file for 'define #{kind}'"
  sheet_error UnknownSettingError, name : String,
    message: "unknown setting '#{name}'#{Diagnostics::Hint.for(name, Settings::NAMES)}"
  sheet_error UnknownTargetError, name : String,
    message: "unknown target '#{name}'#{Diagnostics::Hint.for(name, Baking::Result::TARGETS)}"

  sheet_error UnknownTypeError < Diagnostics::UnknownNameError, type : String, types : Enumerable(String),
    message: "unknown type '#{type}'#{Diagnostics::Hint.for(type, types)}"
end
