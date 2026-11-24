require "../diagnostics/errors"

module Ctt::Declarations
  include ErrorMacros

  sheet_error UnquotedTextError, text : String,
    message: "expected a value, found '#{text}'; quote text, as in \"#{text}\""
end
