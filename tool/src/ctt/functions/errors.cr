require "../transforming/errors"

module Ctt::Functions
  include ErrorMacros

  sheet_error AppendOnSingleError < Transforming::CallFailedError, field : String,
    message: "'append()' adds items to a list, and '#{field}' isn't one"

  sheet_error ArgumentCountError < Transforming::CallFailedError, function : String, arguments : Range(Int32, Int32),
    given : Int32, message: "'#{function}()' takes #{ArgumentCountError.counted(arguments)}, not #{given}" do
    COUNT_WORDS = {0 => "no", 1 => "one", 2 => "two", 3 => "three", 4 => "four"}

    def self.counted(arguments : Range(Int32, Int32)) : String
      least = COUNT_WORDS[arguments.begin]
      noun = arguments.begin == 1 ? "argument" : "arguments"
      return "at least #{least} #{noun}" if arguments.end == Function::MANY
      return "#{least} #{noun}" if arguments.size == 1

      "#{least} or #{COUNT_WORDS[arguments.end]} arguments"
    end
  end

  sheet_error KeysOfHashError < Transforming::CallFailedError, given : String,
    message: "'keys()' takes a hash, not #{given}"

  sheet_error KeyTypeError < Transforming::CallFailedError, call : String, given : String,
    message: "'#{call}' gives a key, which takes text, not #{given}"
  sheet_error NoKeyError < Transforming::CallFailedError, call : String, node : Domain::Node, attribute : String,
    message: "'#{call}' gives no key on #{node.node_type.keyword} '#{node.shown_ref_id}', which has no '#{attribute}'"

  sheet_error KeyOfError < Transforming::CallFailedError, given : String,
    message: "'key()' takes a hash entry or a node, not #{given}"

  sheet_error OfValueError < Transforming::CallFailedError, given : String,
    message: "'attr()' takes a node after 'of', not #{given}"

  sheet_error RemoveOnSingleError < Transforming::CallFailedError, field : String,
    message: "'remove()' takes items out of a list, and '#{field}' isn't one"

  sheet_error ValueOfError < Transforming::CallFailedError, given : String,
    message: "'value()' takes a hash entry or a node, not #{given}"

  sheet_error UnknownCustomPropertyError < Diagnostics::UnknownNameError, name : String, names : Enumerable(String),
    message: "unknown custom property '#{name}'#{Diagnostics::Hint.for(name, names)}"
end
