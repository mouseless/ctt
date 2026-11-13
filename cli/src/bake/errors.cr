require "./error"

module Bake
  class CLI
    include ErrorMacros

    # A command line bake can't run: printed with the usage, exit code 2.
    plain_error UsageError, Exception, problem : String, message: problem

    plain_error EntryAfterCommandError, UsageError, entry : String, command : String,
      message: "Put the entry sheet before the command: bake #{entry} #{command}"
    plain_error EntryCountError, UsageError, count : Int32, message: "Pass one entry sheet, not #{count}"
    plain_error HelpArgumentsError, UsageError, count : Int32, message: "help takes one topic, not #{count}"
    plain_error InspectArgumentsError, UsageError, count : Int32,
      message: "inspect takes a target and a selector, not #{count} arguments"
    plain_error InspectSelectorError, UsageError, target : String,
      message: "inspect needs a selector, as in bake inspect #{target} 'class#order'"
    plain_error InspectTargetError, UsageError,
      message: "inspect needs a target, as in bake inspect source 'class#order'"
    plain_error InspectTargetFirstError, UsageError,
      message: "inspect needs a target first, as in bake inspect source 'class'"
    plain_error LimitError, UsageError, value : String,
      message: "--limit takes a number of lines above 0, not '#{value}'"
    plain_error MissingValueError, UsageError, option : String, message: "Missing value for #{option}"
    plain_error NoEntryError, UsageError, message: "No #{Project::ENTRY} here; pass an entry sheet"
    plain_error NoEntryInFolderError, UsageError, folder : String, message: "No #{Project::ENTRY} in '#{folder}'"
    plain_error NoSheetError, UsageError, given : String, message: "No sheet '#{given}'"
    plain_error UnknownChoiceError, UsageError, option : String, noun : String, value : String, choices : Array(String),
      message: "#{option}: unknown #{noun} '#{value}'; use #{choices[...-1].join(", ")} or #{choices.last}"
    plain_error UnknownOptionError, UsageError, option : String, message: "Unknown option: #{option}"
    plain_error NoSectionError, Exception, words : String, message: "no help section holds '#{words}'"
    plain_error PeopleTopicError, UsageError, topic : String,
      message: "help topic '#{topic}' is for people; agents read 'bake help language', " \
               "and 'bake help unbuilt' for what isn't built yet"
    plain_error UnknownTopicError, UsageError, topic : String, names : Array(String),
      message: "unknown help topic '#{topic}'#{Diagnostics::Hint.for(topic, names)}"

    # An option or command the docs promise but bake doesn't build yet:
    # exit code 1.
    plain_error UnsupportedError, Exception, name : String, message: "error: '#{name}' is not supported yet"
    located_error WriteFailedError, path : String, reason : String, message: "can't write '#{path}': #{reason}"
  end
end
