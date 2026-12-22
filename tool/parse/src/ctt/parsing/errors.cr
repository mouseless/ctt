require "../diagnostics/errors"

module Ctt::Parsing
  include ErrorMacros

  ALLOWED_SEARCH = "'codes a rule allows'"

  abstract class InvalidExportPathError < Diagnostics::SheetError
    CODE = "invalid-export-path"
  end

  abstract class ReservedLayerNameError < Diagnostics::SheetError
    CODE = "reserved-layer-name"
  end

  sheet_error AttributeDashesError < Diagnostics::SyntaxError,
    message: "an attribute name joins its words with one '-', not '#{TokenParser::SEPARATOR}'"
  sheet_error BareJsonError < Diagnostics::SyntaxError,
    message: "expected a value, found '#{Tokenizer::JSON_OPEN}'; JSON goes in #{Syntax::Value::WORD_JSON}()"
  sheet_error BracketListError, message: "a list takes no brackets; separate its values with commas"
  sheet_error ConfigJsonListError < Diagnostics::SyntaxError,
    message: "@config takes #{Syntax::Value::WORD_JSON}() alone, not in a list"
  sheet_error ConfigValueError < Diagnostics::SyntaxError, value : String,
    message: "@config takes literals, entries, empty, none, var() or #{Syntax::Value::WORD_JSON}(), not '#{value}'"
  sheet_error CustomAutoError < Diagnostics::SyntaxError, message: "a custom attribute has nothing for 'auto' to fill"
  sheet_error DeclarationOutsideRuleError < Diagnostics::SyntaxError, message: "a declaration goes in a rule's block"
  sheet_error DefaultAfterOrderError < Diagnostics::SyntaxError, message: "'!default' goes before the order"
  sheet_error DefaultBeforeBlockError < Diagnostics::SyntaxError, message: "a node's '!default' goes after its '}'"
  sheet_error DefaultPlacementError < Diagnostics::SyntaxError,
    message: "'!default' goes on declarations, nodes, settings and custom attributes"
  sheet_error DefaultTwiceError < Diagnostics::SyntaxError, message: "one '!default' is enough; this is the second"
  sheet_error DoubleAmpersandError, message: "'&' stands once in a selector"
  sheet_error ErrorAloneError < Diagnostics::SyntaxError, message: "'#{BlockParser::ERROR}' stands alone in its block"
  sheet_error ErrorInMapError < Diagnostics::SyntaxError,
    message: "'#{BlockParser::ERROR}' goes in a rule of #{SheetParser::AT_RULE_SOURCE} or " \
             "#{SheetParser::AT_RULE_TARGET}, not #{SheetParser::AT_RULE_MAP}"
  sheet_error ErrorInExportError < Diagnostics::SyntaxError,
    message: "'#{BlockParser::ERROR}' goes in a rule of #{SheetParser::AT_RULE_SOURCE} or " \
             "#{SheetParser::AT_RULE_TARGET}, not #{SheetParser::AT_RULE_EXPORT}"
  sheet_error ErrorInNodeError < Diagnostics::SyntaxError,
    message: "'#{BlockParser::ERROR}' goes in a rule's block, not a node's"
  sheet_error EscapeError < Diagnostics::SyntaxError, escape : String,
    message: "'\\#{escape}' is not an escape JSON has"
  sheet_error ExpectedError < Diagnostics::SyntaxError, expected : String, found : String,
    message: "expected #{expected}, found #{found}"
  sheet_error ExpectedPseudoNodeError < Diagnostics::SyntaxError,
    message: "expected '::x' before '->', the attribute it crosses"
  sheet_error ExpectedValueError < Diagnostics::SyntaxError, suffix : String,
    message: "expected a value before '!#{suffix}'"
  sheet_error ExportPathDotError < InvalidExportPathError, path : String, leading : Bool,
    message: leading ? "'#{path}' starts with './'; out-dir is where every path starts" : "'#{path}' has a '.' part"
  sheet_error ExportPathEmptyPartError < InvalidExportPathError, path : String,
    message: "'#{path}' has an empty part"
  sheet_error ExportPathFileError < InvalidExportPathError, path : String, message: "'#{path}' names no file"
  sheet_error ExportPathGlobError < InvalidExportPathError, path : String,
    message: "'#{path}' is a glob; an export writes one file"
  sheet_error ExportPathOutsideError < InvalidExportPathError, path : String, message: "'#{path}' leaves out-dir"
  sheet_error FamilyAttributeError < Diagnostics::SyntaxError, message: "a family holds node types, not attributes"
  sheet_error FamilyInFamilyError < Diagnostics::SyntaxError, name : String,
    message: "a family goes at a schema's top level; name it here bare, as '#{name};'"
  sheet_error FamilyInNodeTypeError < Diagnostics::SyntaxError,
    message: "a family goes at a schema's top level, not in a node type"
  sheet_error GlobalAnchorError < Diagnostics::SyntaxError,
    message: "a global order takes an anchor: min, max, absolutemin or absolutemax"
  sheet_error ItemsShapeError < Diagnostics::SyntaxError, pseudo_extension : String,
    message: "':#{pseudo_extension}()' tests the node itself; a type or a path goes through ':is()'"
  sheet_error LeadingZeroError < Diagnostics::SyntaxError, number : String,
    message: "number '#{number}' has a leading zero"
  sheet_error MarkerAfterOrderError < Diagnostics::SyntaxError, marker : String,
    message: "'!#{marker}' goes before the order"
  sheet_error MarkerInExportError < Diagnostics::SyntaxError, marker : String,
    message: "'!#{marker}' goes in a rule of #{SheetParser::AT_RULE_SOURCE}, #{SheetParser::AT_RULE_MAP} or " \
             "#{SheetParser::AT_RULE_TARGET}, not #{SheetParser::AT_RULE_EXPORT}"
  sheet_error MarkerPlacementError < Diagnostics::SyntaxError, marker : String,
    message: "'!#{marker}' goes on at-rules and rules"
  sheet_error MissingOrderError < Diagnostics::SyntaxError, message: "expected an order after '!'"
  sheet_error MixedConfigValuesError < Diagnostics::SyntaxError, message: "@config takes literals or entries, not both"
  sheet_error NameAfterMarkerError < Diagnostics::SyntaxError, marker : String,
    message: "expected a name right after '#{marker}'"
  sheet_error NumberRangeError < Diagnostics::SyntaxError, number : String,
    message: "number '#{number}' is out of range" do
    IN_JSON = /\AInvalid (?:Int64|Float64): "([^"]+)"/
  end
  sheet_error OffsetLastError < Diagnostics::SyntaxError, message: "an offset ends an order"
  sheet_error OffsetWordLayerError < ReservedLayerNameError, name : String, message: "'#{name}' is reserved for offsets"
  sheet_error OrderNamesError < Diagnostics::SyntaxError, message: "an order takes a tier and a level at most"
  sheet_error OrderOutOfBoundsError, word : String, global : Bool = false, past_end : Bool = true,
    message: OrderOutOfBoundsError.problem(word, global, past_end) do
    def self.problem(word : String, global : Bool, past_end : Bool) : String
      bounds = "#{Layers::Matrix::OFFSETS.begin} to +#{Layers::Matrix::OFFSETS.end}"
      return "'#{word}' is past the level's bounds, #{bounds}" unless global
      return "'#{word}' goes past absolutemax, the last order of all" if past_end

      "'#{word}' goes before absolutemin, the first order of all"
    end
  end
  sheet_error OrderWordLayerError < ReservedLayerNameError, name : String, message: "'#{name}' is reserved for orders"
  sheet_error PathEndError < Diagnostics::SyntaxError, pseudo_extension : String,
    message: "'#{pseudo_extension}' takes paths ending at the node"
  sheet_error PositionFromOneError < Diagnostics::SyntaxError, pseudo_extension : String, given : String,
    message: "':#{pseudo_extension}()' counts from 1, not #{given}"
  sheet_error PostfixCallError < Diagnostics::SyntaxError, name : String,
    message: "calls are prefix: write '#{name}(…)'"
  sheet_error RootBlockError < Diagnostics::SyntaxError,
    message: "'cttl' is the root: its attributes go at the block's top level"
  sheet_error SchemaPlacementError < Diagnostics::SyntaxError, message: "a schema import takes no block"
  sheet_error SecondOrderError < Diagnostics::SyntaxError, message: "one order is enough; this is the second"
  sheet_error SemicolonBeforeBraceError < Diagnostics::SyntaxError, message: "expected ';' before '}'"
  sheet_error SpaceAfterColonError < Diagnostics::SyntaxError, message: "expected whitespace after ':'"
  sheet_error StandAloneError < Diagnostics::SyntaxError, value : String, within : String = LIST,
    message: "'#{value}' stands alone, not in #{within}" do
    LIST = "a list"
    CALL = "a call"
  end
  sheet_error TypeAfterAmpersandError < Diagnostics::SyntaxError, node_type : String,
    message: "write the type before '&', '#{node_type}&', not '&#{node_type}'"
  sheet_error TypeOnParentTypeError < Diagnostics::SyntaxError, parent : String, node_type : String,
    message: "'#{parent}' names a node type already; '#{node_type}&' can't add one"
  sheet_error UnallowedCodeError < Diagnostics::SyntaxError, code : String,
    message: "a rule can't allow '#{code}'", hint: Diagnostics::SearchHelp.new(ALLOWED_SEARCH)
  sheet_error UnclosedCommentError < Diagnostics::SyntaxError, message: "unclosed comment"
  sheet_error UnclosedError < Diagnostics::SyntaxError, opener : String, message: "unclosed '#{opener}'"
  sheet_error UnclosedStringError < Diagnostics::SyntaxError, message: "unclosed string"
  sheet_error UnexpectedCharacterError, char : Char, message: "unexpected character '#{char}'"
  sheet_error UnknownAtRuleError < Diagnostics::UnknownNameError, name : String, names : Enumerable(String),
    message: "unknown at-rule '#{name}'#{name.naming.hint(names)}"
  sheet_error UnknownFunctionError < Diagnostics::UnknownNameError, name : String, names : Enumerable(String),
    message: "unknown function '#{name}'#{name.naming.hint(names)}"
  sheet_error SchemaTypeCallError < Diagnostics::UnknownNameError, name : String,
    message: "unknown function '#{name}'; '#{name}()' is a schema type, declared in a schema block, " \
             "never called in a rule"
  sheet_error UnknownPseudoExtensionError < Diagnostics::UnknownNameError, name : String, names : Enumerable(String),
    message: "unknown pseudo-extension '#{name}'#{name.naming.hint(names)}"
end
