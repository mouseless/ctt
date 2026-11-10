require "../diagnostics/errors"

module Bake::Loading
  include ErrorMacros

  sheet_error MissingFileError, path : String, message: "no file '#{path}'"

  # An import naming no file; a bare path was looked up in the search paths.
  sheet_error MissingSheetError, path : String, searched : Bool,
    message: "no sheet '#{path}'#{" in the search paths" if searched}",
    hint: (Diagnostics::AddSearchPath.new if searched)

  sheet_error MissingSourceFileError, kind : String, message: "no file for 'define #{kind}'"
  sheet_error ModelWithoutMetamodelError, message: "'define model' needs a 'define metamodel'"
  sheet_error UnknownSettingError, name : String, message: "unknown setting '#{name}'#{Diagnostics::Hint.for(name, Settings::NAMES)}"
  sheet_error UnknownTargetError, name : String, message: "unknown target '#{name}'#{Diagnostics::Hint.for(name, Baking::Result::TARGETS)}"
end
