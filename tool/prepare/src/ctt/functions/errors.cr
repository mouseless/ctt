require "../error"

module Ctt::Functions
  include ErrorMacros

  abstract class CallFailedError < Diagnostics::SheetError
    CODE = "call-failed"
  end

  sheet_error AddOnSingleError < CallFailedError, function : String, attribute : String,
    message: "'#{function}()' adds items to a list, and '#{attribute}' isn't one"
  sheet_error ArgumentCountError < CallFailedError, function : String, arguments : Range(Int32, Int32),
    given : Int32, message: "'#{function}()' takes #{ArgumentCountError.counted(arguments)}, not #{given}" do
    COUNT_WORDS = {0 => "no", 1 => "one", 2 => "two", 3 => "three", 4 => "four"}

    def self.counted(arguments : Range(Int32, Int32)) : String
      least = COUNT_WORDS[arguments.begin]
      noun = "argument".wording.inflected(arguments.begin)
      return "at least #{least} #{noun}" if arguments.end == Function::MANY
      return "#{least} #{noun}" if arguments.size == 1

      "#{least} or #{COUNT_WORDS[arguments.end]} arguments"
    end
  end
  sheet_error EnumOutsideError < CallFailedError, attribute : String,
    message: "'enum()' gives an enum's name, and '#{attribute}' holds no enum"
  sheet_error ItemOutsideError < CallFailedError,
    message: "'item()' reads the item of a sort() or to-sorted() key, :some() or :every(), and there's none here"
  sheet_error KeyOfError < CallFailedError, given : String,
    message: "'key()' takes a hash entry or a node, not #{given}"
  sheet_error KeysOfError < CallFailedError, given : String,
    message: "'keys()' takes a hash or nodes, not #{given}"
  sheet_error ListExpectedError < CallFailedError, function : String, given : String,
    message: "'#{function}()' takes a list, not #{given}"
  sheet_error OfValueError < CallFailedError, given : String,
    message: "'attr()' takes a node after 'of', not #{given}"
  sheet_error RemoveOnSingleError < CallFailedError, attribute : String,
    message: "'remove()' takes items out of a list, and '#{attribute}' isn't one"
  sheet_error ReorderOnSingleError < CallFailedError, function : String, attribute : String,
    message: "'#{function}()' reorders a list or a hash, and '#{attribute}' isn't one"
  sheet_error SourceVarInSourceError < CallFailedError,
    message: "'source-var()' reads a source's custom attribute in a target or a map rule; " \
             "a source rule reads its own with var()"
  sheet_error UnknownCustomAttributeError < Diagnostics::UnknownNameError, name : String, names : Enumerable(String),
    message: "unknown custom attribute '#{name}'#{name.naming.hint(names)}"
  sheet_error UnorderedSortKeysError < CallFailedError, call : String, keys : String,
    message: "'#{call}' sorts by #{keys}, which have no order"
  sheet_error ValueOfError < CallFailedError, given : String,
    message: "'value()' takes a hash entry or a node, not #{given}"
end
