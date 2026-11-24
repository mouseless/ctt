require "../error"

module Ctt::Diagnostics
  include ErrorMacros

  plain_error SheetError, Error, @position : Position, problem : String, hint : NextStep? = nil, code : String? = nil,
    message: Diagnostic.at(@position, Diagnostic::SEVERITY_ERROR, problem, hint, code) do
    getter position : Position

    def with_hint(hint : NextStep) : SheetError
      SheetError.new(position, diagnostic.problem, hint, diagnostic.code)
    end
  end

  abstract class SyntaxError < SheetError
    CODE = "syntax-error"
  end

  abstract class UnknownNameError < SheetError
    CODE = "unknown-name"
  end

  sheet_error InvalidJsonError, problem : String, message: problem.sub(WHERE, "") do
    WHERE = / at line \d+, column \d+\z/
  end

  sheet_error NotSupportedError, what : String, message: "'#{what}' is not supported yet"

  located_error TreeError, problem : String, message: problem

  abstract class UnbuiltError < Error
    CODE = "not-supported"
  end
end
