module Ctt
  class CLI
    # The help text's layout: OptionParser's columns, the descriptions wrapped
    # to fit them, and the environment variables laid out as options are.
    module Usage
      HELP_WIDTH  = 80
      HELP_COLUMN = 37

      BANNER = "Usage: cttt [<entry>] [run] [options]\n" +
               "       cttt [<entry>] inspect <pass> <selector> [options]\n" +
               "       cttt [<entry>] check [options]\n" +
               "       cttt help [<topic>]\n" +
               "The entry is a sheet, or a folder with #{Project::ENTRY}; the current folder\n" +
               "by default.\n\n" +
               "Every command:"

      # OptionParser puts a description's later lines under its column.
      def self.described(text : String) : String
        lines = [""]
        text.split(' ').each do |word|
          lines << "" if !lines.last.empty? && lines.last.size + 1 + word.size > HELP_WIDTH - HELP_COLUMN
          lines[-1] = lines.last.empty? ? word : "#{lines.last} #{word}"
        end

        lines.join('\n')
      end

      def self.environment : String
        variables = {
          Workspace::ENV_LIBS          => "Search paths after --lib, split like PATH",
          Reporter::ENV_LINK_FORMAT    => "How locations link, with {host}, {path}, {line} and {column}",
          Agent::ENV_AGENT             => "1 turns --agent on, 0 keeps it off, as --human does",
          Agent::ENV_ANY_AGENT         => "Set by an agent, with its name: turns --agent on",
          Agent::ENV_AGENTS.join(", ") => "Set by those agents: turn --agent on",
          Options::ENV_GUEST           => "1 is --guest (not supported yet)",
          Reporter::ENV_NO_COLOR       => "Any value: no colours, as --color never",
        }

        "\nEnvironment:\n" + variables.join('\n') { |name, text| variable(name, text) }
      end

      private def self.variable(name : String, text : String) : String
        head = "    #{name}"
        text = described(text).gsub('\n', "\n" + " " * HELP_COLUMN)
        return "#{head}\n#{" " * HELP_COLUMN}#{text}" if head.size >= HELP_COLUMN - 1

        head.ljust(HELP_COLUMN) + text
      end
    end
  end
end
