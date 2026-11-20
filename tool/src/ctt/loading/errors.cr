require "../diagnostics/errors"

module Ctt::Loading
  include ErrorMacros

  # A path naming no file; a bare one was looked up in the search paths,
  # and a glob matched none.
  sheet_error MissingFileError, path : String, searched : Bool = false,
    message: MissingFileError.text(path, searched),
    hint: (Diagnostics::AddSearchPath.new if searched) do
    def self.text(path : String, searched : Bool) : String
      return "no file matches '#{path}'" if Paths.glob?(path)

      "no file '#{path}'#{" in the search paths" if searched}"
    end
  end

  sheet_error MissingSchemaError, message: "the source tree has no schema"
  # `match(n)` past the wildcards of the import's pattern.
  sheet_error MissingWildcardError, index : String, pattern : String, count : Int32,
    message: "'match(#{index})' names wildcard #{index}, but '#{pattern}' has #{count}"
  sheet_error UnknownSettingError < Diagnostics::UnknownNameError, name : String,
    message: "unknown setting '#{name}'#{Diagnostics::Hint.for(name, Settings::NAMES)}"

  sheet_error UnknownTypeError < Diagnostics::UnknownNameError, type : String, types : Enumerable(String),
    message: "unknown type '#{type}'#{Diagnostics::Hint.for(type, types)}"
end
