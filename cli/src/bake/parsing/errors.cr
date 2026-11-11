require "../diagnostics/errors"

module Bake::Parsing
  include ErrorMacros

  sheet_error AfterSelectorError, found : String, message: "unexpected #{found} after the selector"
  sheet_error BracketedListError, message: "a list takes no brackets; separate its values with commas"
  sheet_error DefaultPlacementError, message: "'!default' goes on declarations and custom properties"
  sheet_error DoubleAmpersandError, message: "'&' stands once in a selector"

  # "expected a name, found '}'": what the grammar wanted, and what it got.
  sheet_error ExpectedError < Diagnostics::SyntaxError, expected : String, found : String,
    message: "expected #{expected}, found #{found}"

  # An export path that isn't a plain path inside out-dir; the base of
  # every error with this code.
  abstract class InvalidExportPathError < Diagnostics::SheetError
    CODE = "invalid-export-path"
  end

  sheet_error ExportPathGlobError < InvalidExportPathError, path : String,
    message: "'#{path}' is a glob; an export writes one file"
  sheet_error ExportPathOutsideError < InvalidExportPathError, path : String, message: "'#{path}' leaves out-dir"
  sheet_error ExportPathDotError < InvalidExportPathError, path : String,
    message: "'#{path}' starts with './'; out-dir is where every path starts"
  sheet_error JoinedTextsError < Diagnostics::SyntaxError, message: "texts never join side by side; concat() joins them"
  sheet_error MissingOrderError, message: "expected an order after '!'"
  sheet_error NameAfterMarkerError, marker : String, message: "expected a name right after '#{marker}'"
  sheet_error PastBoundsError, word : String, message: "'#{word}' is past the slot's bounds"
  sheet_error PositionLastError, message: "a position ends an order"
  sheet_error PostfixCallError < Diagnostics::SyntaxError, name : String,
    message: "calls are prefix: write '#{name}(…)'"
  sheet_error SecondOrderError, message: "one order is enough; this is the second"
  sheet_error SemicolonBeforeBraceError < Diagnostics::SyntaxError, message: "expected ';' before '}'"
  sheet_error SpaceAfterColonError < Diagnostics::SyntaxError, message: "expected whitespace after ':'"
  sheet_error StandAloneError < Diagnostics::SyntaxError, value : String,
    message: "'#{value}' stands alone, not in a list"
  sheet_error UnclosedCommentError < Diagnostics::SyntaxError, message: "unclosed comment"
  sheet_error UnclosedError < Diagnostics::SyntaxError, opener : String, message: "unclosed '#{opener}'"
  sheet_error UnclosedStringError < Diagnostics::SyntaxError, message: "unclosed string"
  sheet_error UnknownAtRuleError < Diagnostics::UnknownNameError, name : String, names : Enumerable(String),
    message: "unknown at-rule '#{name}'#{Diagnostics::Hint.for(name, names)}"
  sheet_error UnknownFunctionError < Diagnostics::UnknownNameError, name : String, names : Enumerable(String),
    message: "unknown function '#{name}'#{Diagnostics::Hint.for(name, names)}"
  sheet_error UnexpectedCharacterError, char : Char, message: "unexpected character '#{char}'"
end
