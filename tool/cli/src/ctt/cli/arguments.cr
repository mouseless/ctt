module Ctt
  class CLI
    class Arguments
      getter entry : String?
      getter command = COMMAND_RUN
      getter question : Diagnostics::Question?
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

      private def reject_foreign(scoped : Array(String)) : Nil
        foreign = scoped.find { |option| !Options::SCOPED_OPTIONS[option].includes?(@command) }
        raise UnknownOptionError.new(foreign) if foreign
      end

      private def inspect_arguments(rest : Array(String), options : Options) : Nil
        raise InspectRuleKindError.new if rest.empty?

        rule_kind = rest.shift
        raise InspectRuleKindFirstError.new unless Transforming::Result::RULE_KINDS.includes?(rule_kind)

        raise InspectSelectorError.new(rule_kind) if rest.empty?
        raise InspectArgumentsError.new(rest.size + 1) if rest.size > 1

        @question = Diagnostics::Question.new(
          rule_kind, rest[0], options.id?, options.misses?, options.misses_selector, @entry, options.libs,
        )
      end

      private def help_arguments(rest : Array(String), agent : Bool) : Nil
        raise HelpArgumentsError.new(rest.size) if rest.size > 2 || (rest.size == 2 && !Help.parent?(rest.first, agent))

        name = rest.join(Help::SUBTOPIC_SEPARATOR).presence || return
        return @topic = agent_section(rest.first, rest.last, name) if agent && rest.size == 2

        topic = Help.find(name)
        raise UnknownTopicError.new(name, Help.names(agent)) unless topic && (agent || topic.human)
        raise PeopleTopicError.new(name) if agent && !topic.agent

        @topic = name
      end

      private def agent_section(parent : String, section : String, name : String) : String
        return name if Help.agent_section(parent, section)

        sections = Help.section_names(Help.find(parent).not_nil!)
        names = sections.map { |each| "#{parent}#{Help::SUBTOPIC_SEPARATOR}#{each}" }

        raise UnknownTopicError.new(name, names)
      end

      private def reject_extra(rest : Array(String)) : Nil
        return if rest.empty?

        raise EntryAfterCommandError.new(rest.first, @command) if @entry.nil? && rest.size == 1

        raise EntryCountError.new(rest.size + 1)
      end
    end
  end
end
