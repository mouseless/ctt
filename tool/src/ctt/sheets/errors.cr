require "../diagnostics/errors"

module Ctt::Sheets
  include ErrorMacros

  sheet_error MissingFileError, path : String, searched : Bool = false,
    message: MissingFileError.text(path, searched),
    hint: (Diagnostics::AddSearchPath.new if searched) do
    def self.text(path : String, searched : Bool) : String
      return "no file matches '#{path}'" if SheetPath.glob?(path)

      "no file '#{path}'#{" in the search paths" if searched}"
    end
  end
end
