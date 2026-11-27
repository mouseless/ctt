require "../error"

module Ctt::Diagnostics
  include ErrorMacros

  plain_error SheetError, Error, @position : Position, problem : String, hint : NextStep? = nil, code : String? = nil,
    message: Diagnostic.at(@position, Diagnostic::SEVERITY_ERROR, problem, hint, code) do
    getter position : Position
  end

  abstract class SyntaxError < SheetError
    CODE = "syntax-error"
  end

  abstract class UnknownNameError < SheetError
    CODE = "unknown-name"
  end

  sheet_error NotSupportedError, what : String, message: "'#{what}' is not supported yet"
end
