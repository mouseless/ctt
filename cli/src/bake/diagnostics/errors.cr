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

  # JSON that doesn't parse, at the line and column the parser gives.
  sheet_error InvalidJsonError, problem : String, message: problem.sub(WHERE, "") do
    WHERE = / at line \d+, column \d+\z/
  end

  # A problem in the model's or metamodel's data, at the file it came from.
  located_error ModelError, problem : String, message: problem

  # A name nothing defines, `what` saying what it names (an at-rule, a
  # kind...), with the closest known one.
  sheet_error UnknownNameError, what : String, name : String, names : Enumerable(String),
    message: "unknown #{what} '#{name}'#{Hint.for(name, names)}"

  # A construct the language has but bake doesn't build yet.
  sheet_error NotSupportedError, what : String, message: "'#{what}' is not supported yet"
end
