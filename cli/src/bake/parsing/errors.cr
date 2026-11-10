require "../diagnostics/errors"

module Bake::Parsing
  include ErrorMacros

  # A sheet that doesn't parse; the base of every error with this code.
  abstract class SyntaxError < Diagnostics::SheetError
    CODE = "syntax-error"
  end

  sheet_error AfterSelectorError, found : String, message: "unexpected #{found} after the selector"
  sheet_error BracketedListError, message: "a list takes no brackets; separate its values with commas"
  sheet_error DefaultPlacementError, message: "'!default' goes on declarations and custom properties"

  # "expected a name, found '}'": what the grammar wanted, and what it got.
  sheet_error ExpectedError < SyntaxError, expected : String, found : String, message: "expected #{expected}, found #{found}"
  sheet_error MissingOrderError, message: "expected an order after '!'"
  sheet_error NameAfterMarkerError, marker : String, message: "expected a name right after '#{marker}'"
  sheet_error NestedRuleError, message: "a rule inside a rule is not supported yet"
  sheet_error PastBoundsError, word : String, message: "'#{word}' is past the slot's bounds"
  sheet_error PositionLastError, message: "a position ends an order"
  sheet_error PropertyFilterError, message: "an annotation's properties hold values, not members"
  sheet_error SecondOrderError, message: "one order is enough; this is the second"
  sheet_error SemicolonBeforeBraceError < SyntaxError, message: "expected ';' before '}'"
  sheet_error SpaceAfterColonError < SyntaxError, message: "expected whitespace after ':'"
  sheet_error UnclosedCommentError < SyntaxError, message: "unclosed comment"
  sheet_error UnclosedError < SyntaxError, opener : String, message: "unclosed '#{opener}'"
  sheet_error UnclosedStringError < SyntaxError, message: "unclosed string"
  sheet_error UnexpectedCharacterError, char : Char, message: "unexpected character '#{char}'"
end
