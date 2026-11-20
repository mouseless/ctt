module Ctt
  class CLI
    # `[<entry>] [<command>] [<arguments>]`: a command's name always reads as
    # the command; anything else before it is the entry.
    class Arguments
      getter entry : String?
      getter command = COMMAND_RUN
      getter question : Output::Question?
      getter topic : String?

      def initialize(options : Options)
        rest = options.positionals.dup
        @entry = rest.shift unless rest.empty? || COMMANDS.includes?(rest.first)
        @command = rest.shift if COMMANDS.includes?(rest.first?)
        reject_foreign(options.scoped)
        case @command
        when COMMAND_INSPECT then inspect_arguments(rest, options)
        when COMMAND_HELP    then help_arguments(rest, options.for_agent?)
        else                      reject_extra(rest)
        end
      end

      # An option another command owns is unknown to this one.
      private def reject_foreign(scoped : Array(String)) : Nil
        foreign = scoped.find { |option| Options::SCOPED_OPTIONS[option] != @command }
        raise UnknownOptionError.new(foreign) if foreign
      end

      # `<target> <selector>`, its `::x` naming an attribute, or a rule's
      # location in place of the selector.
      private def inspect_arguments(rest : Array(String), options : Options) : Nil
        raise InspectTargetError.new if rest.empty?

        target = rest.shift
        raise InspectTargetFirstError.new unless Transforming::Result::TARGETS.includes?(target)
        raise InspectSelectorError.new(target) if rest.empty?
        raise InspectArgumentsError.new(rest.size + 1) if rest.size > 1

        @question = Output::Question.new(target, rest[0], options.id?, options.misses?)
      end

      # `[<topic>]`: one of the docs cttt carries.
      private def help_arguments(rest : Array(String), agent : Bool) : Nil
        raise HelpArgumentsError.new(rest.size) if rest.size > 1

        name = rest.first? || return
        topic = Help.find(name)
        raise UnknownTopicError.new(name, Help.names(agent)) unless topic && (agent || topic.human)
        raise PeopleTopicError.new(name) if agent && !topic.agent

        @topic = name
      end

      private def reject_extra(rest : Array(String)) : Nil
        return if rest.empty?

        raise EntryAfterCommandError.new(rest.first, @command) if @entry.nil? && rest.size == 1

        raise EntryCountError.new(rest.size + 1)
      end
    end
  end
end
