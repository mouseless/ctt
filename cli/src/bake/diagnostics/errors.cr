require "./sheet_error"

module Bake::Diagnostics
  include ErrorMacros

  # JSON that doesn't parse, at the line and column the parser gives.
  sheet_error InvalidJsonError, problem : String, message: problem.sub(WHERE, "") do
    WHERE = / at line \d+, column \d+\z/
  end

  # A construct the language has but bake doesn't build yet.
  sheet_error NotSupportedError, what : String, message: "'#{what}' is not supported yet"
end
