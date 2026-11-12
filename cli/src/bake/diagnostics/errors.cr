require "../error"

module Bake::Diagnostics
  include ErrorMacros

  # An error at a position in a sheet; `message:` is the diagnostic `Error`
  # takes. The base of every `sheet_error`.
  plain_error SheetError, Error, @position : Position, problem : String, hint : NextStep? = nil, code : String? = nil,
    message: Diagnostic.at(@position, Diagnostic::ERROR, problem, hint, code) do
    getter position : Position

    # The same error, with a next step to try.
    def with_hint(hint : NextStep) : SheetError
      SheetError.new(position, diagnostic.problem, hint, diagnostic.code)
    end
  end

  # A sheet that doesn't parse; the base of every error with this code.
  abstract class SyntaxError < SheetError
    CODE = "syntax-error"
  end

  # A name nothing defines: an at-rule, a node type, a tier...; the base of every
  # error with this code, each naming the closest known one.
  abstract class UnknownNameError < SheetError
    CODE = "unknown-name"
  end

  # JSON that doesn't parse, at the line and column the parser gives.
  sheet_error InvalidJsonError, problem : String, message: problem.sub(WHERE, "") do
    WHERE = / at line \d+, column \d+\z/
  end

  # A construct the language has but bake doesn't build yet.
  sheet_error NotSupportedError, what : String, message: "'#{what}' is not supported yet"

  # A problem in the tree's or schema's data, at the file it came from.
  located_error TreeError, problem : String, message: problem
end
