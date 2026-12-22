require "../diagnostics/errors"

module Ctt::Exports
  include ErrorMacros

  sheet_error BuiltPathError < Parsing::InvalidExportPathError, problem : String, node : String,
    message: "#{problem}, on #{node}"
  sheet_error ExportFileClashError, path : String, first : String, second : String,
    message: "'#{path}' is written by #{first} and #{second}"
  sheet_error NoPathError < Parsing::InvalidExportPathError, node : String,
    message: "'#{FILE}' gives no path on #{node}"
end
