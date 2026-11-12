require "../diagnostics/errors"

module Bake::Parsing
  include ErrorMacros

  sheet_error AfterSelectorError < Diagnostics::SyntaxError, found : String,
    message: "unexpected #{found} after the selector"
  sheet_error BracketListError, message: "a list takes no brackets; separate its values with commas"
  # `@source { flag: true; }`: declarations go in a rule's block.
  sheet_error DeclarationOutsideRuleError < Diagnostics::SyntaxError, message: "a declaration goes in a rule's block"
  sheet_error DefaultAfterOrderError < Diagnostics::SyntaxError, message: "'!default' goes before the order"
  sheet_error DefaultPlacementError < Diagnostics::SyntaxError,
    message: "'!default' goes on declarations and custom properties"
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
  # `&class`: a type selector comes first in a compound selector.
  sheet_error TypeAfterAmpersandError < Diagnostics::SyntaxError, node_type : String,
    message: "write the type before '&', '#{node_type}&', not '&#{node_type}'"
  # `class { method& { } }`: `&` pastes `class`, so the compound selector would
  # hold two type selectors.
  sheet_error TypeOnParentTypeError < Diagnostics::SyntaxError, parent : String, node_type : String,
    message: "'#{parent}' names a node type already; '#{node_type}&' can't add one"
  sheet_error MissingOrderError < Diagnostics::SyntaxError, message: "expected an order after '!'"
  sheet_error NameAfterMarkerError < Diagnostics::SyntaxError, marker : String,
    message: "expected a name right after '#{marker}'"

  # A layer named with a word orders use; the base of every error with
  # this code.
  abstract class ReservedLayerNameError < Diagnostics::SheetError
    CODE = "reserved-layer-name"
  end

  sheet_error OffsetWordLayerError < ReservedLayerNameError, name : String, message: "'#{name}' is reserved for offsets"
  sheet_error OrderWordLayerError < ReservedLayerNameError, name : String, message: "'#{name}' is reserved for orders"
  sheet_error OffsetLastError < Diagnostics::SyntaxError, message: "an offset ends an order"
  sheet_error OrderOutOfBoundsError, word : String,
    message: "'#{word}' is past the level's bounds, " \
             "#{TokenNonterminals::OFFSETS.begin} to +#{TokenNonterminals::OFFSETS.end}"
  sheet_error PostfixCallError < Diagnostics::SyntaxError, name : String,
    message: "calls are prefix: write '#{name}(…)'"
  sheet_error SecondOrderError < Diagnostics::SyntaxError, message: "one order is enough; this is the second"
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
