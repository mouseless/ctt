require "option_parser"

module Ctt
  class CLI
    class Options
      MODE_DEV     = "development"
      MODE_PROD    = "production"
      MODE_ALIASES = {"dev" => MODE_DEV, "prod" => MODE_PROD}

      FORMAT_TEXT = "text"
      FORMAT_JSON = "json"
      FORMAT_YAML = "yaml"
      FORMAT_YML  = "yml"

      COLOR_AUTO   = "auto"
      COLOR_ALWAYS = "always"
      COLOR_NEVER  = "never"

      OPTION_DRY       = "--dry"
      OPTION_MAX_DEPTH = "--max-depth"
      OPTION_MISSES    = "--misses"
      OPTION_ID        = "--id"
      OPTION_LIMIT     = "--limit"
      LIMIT_HUMAN      = 20
      LIMIT_AGENT      =  5
      OPTION_SEARCH    = "--search"
      SCOPED_OPTIONS   = {
        OPTION_DRY       => [COMMAND_RUN],
        OPTION_MAX_DEPTH => [COMMAND_RUN, COMMAND_INSPECT],
        OPTION_MISSES    => [COMMAND_INSPECT],
        OPTION_ID        => [COMMAND_INSPECT],
        OPTION_LIMIT     => [COMMAND_INSPECT],
        OPTION_SEARCH    => [COMMAND_HELP],
      }

      ENV_GUEST = "CTT_GUEST"

      HELP_WIDTH  = 80
      HELP_COLUMN = 37
      HELP_BANNER = "Usage: cttt [<entry>] [run] [options]\n" +
                    "       cttt [<entry>] inspect <rule-kind> <selector> [options]\n" +
                    "       cttt [<entry>] check [options]\n" +
                    "       cttt help [<topic> [<name>]]\n" +
                    "The entry is a sheet, or a folder with #{Project::ENTRY}; the current folder\n" +
                    "by default.\n\n" +
                    "Every command:"

      @mode = MODE_DEV
      @color : String?
      @format : String?
      @agent = false
      @human = false
      @unsupported = [] of String

      getter parser : OptionParser
      getter positionals = [] of String
      getter scoped = [] of String
      getter libs = [] of String
      getter search : String?
      @limit : Int32?
      getter max_depth = Transforming::Program::DEFAULT_MAX_DEPTH
      getter? misses = false
      getter misses_selector : String?
      getter? id = false
      getter? help = false
      getter? version = false
      getter? timings = false
      getter? group_diagnostics = true
      getter? dry = false

      def initialize
        @parser = build_parser
      end

      def parse(args : Array(String)) : Nil
        @parser.parse(args)
      end

      def check_mode : Nil
        @mode = MODE_ALIASES[@mode]? || @mode
        check_choice("--mode", "mode", @mode, [MODE_DEV, MODE_PROD])
        return unless for_agent?

        @format ||= FORMAT_YAML
        @color ||= COLOR_NEVER
      end

      def check_output : Nil
        check_choice("--color", "setting", color, [COLOR_AUTO, COLOR_ALWAYS, COLOR_NEVER])
        @format = FORMAT_YAML if @format == FORMAT_YML
        check_choice("--format", "format", format, [FORMAT_TEXT, FORMAT_JSON, FORMAT_YAML])
        @unsupported << ENV_GUEST if ENV[ENV_GUEST]?.presence
        raise UnsupportedError.new(@unsupported.first) unless @unsupported.empty?
      end

      def format : String
        @format || FORMAT_TEXT
      end

      def color : String
        @color || COLOR_AUTO
      end

      def prod? : Bool
        @mode == MODE_PROD
      end

      def limit : Int32
        @limit || (for_agent? ? LIMIT_AGENT : LIMIT_HUMAN)
      end

      def for_agent? : Bool
        !@human && (@agent || Agent.detected?)
      end

      private def build_parser : OptionParser
        OptionParser.new do |options|
          options.banner = HELP_BANNER
          every_command(options)
          options.separator("\n#{COMMAND_RUN}:")
          options.on(OPTION_DRY, described("Run in full but write nothing; say what would be written")) do
            scoped(OPTION_DRY) { @dry = true }
          end
          options.on(
            "#{OPTION_MAX_DEPTH} N",
            described(
              "Fail a target build deeper than N levels; for inspect too " \
              "(default: #{Transforming::Program::DEFAULT_MAX_DEPTH})",
            ),
          ) { |levels| scoped(OPTION_MAX_DEPTH) { @max_depth = max_depth(levels) } }

          inspect_options(options)
          options.separator("\n#{COMMAND_HELP}:")
          options.on("#{OPTION_SEARCH} WORDS", described("Print only the sections holding every word")) do |words|
            scoped(OPTION_SEARCH) { @search = words }
          end

          options.separator(environment)
          options.invalid_option { |option| raise UnknownOptionError.new(option) }
          options.missing_option { |option| raise MissingValueError.new(option) }
          options.unknown_args { |before_dash, after_dash| @positionals.concat(before_dash + after_dash) }
        end
      end

      private def every_command(options : OptionParser) : Nil
        options.on(
          "--lib DIR",
          described(
            "Search DIR for @require and @import paths not starting with ./, ../ or /; " \
            "repeats, before #{Workspace::ENV_LIBS}",
          ),
        ) { |dir| @libs << dir }
        options.on(
          "--mode development|production",
          described("Production fails on warnings; dev and prod for short (default: development)"),
        ) { |mode| @mode = mode }
        options.on(
          "--format text|json|yaml",
          described(
            "Text, or one document with files, dry, diagnostics and answers; yml for yaml (default: text)",
          ),
        ) { |format| @format = format }
        options.on(
          "--color auto|always|never",
          described("Style output; auto styles a terminal (default: auto)"),
        ) { |color| @color = color }
        options.on(
          "--agent",
          described("Run for an agent: --format yaml --color never, unless given; see Environment"),
        ) { @agent = true }
        options.on(
          "--human",
          described("Run for a person, even under an agent: no --agent preset, the people's docs"),
        ) { @human = true }
        options.on(
          "--timings",
          described("Print each stage's time on stderr: parse, prepare, run, write"),
        ) { @timings = true }
        options.on(
          "--no-group-diagnostics",
          described("Print an error repeated at one place on every node, not once with a count"),
        ) { @group_diagnostics = false }
        options.on(
          "--guest",
          described("Talk to the parent process over JSON, as #{ENV_GUEST}=1 does (not supported yet)"),
        ) { @unsupported << "--guest" }
        options.on("-h", "--help", described("Show this help")) { @help = true }
        options.on("--version", described("Print cttt's version")) { @version = true }
      end

      private def inspect_options(options : OptionParser) : Nil
        options.separator("\n#{COMMAND_INSPECT}:")
        options.on(
          "#{OPTION_MISSES} [SELECTOR]",
          described("Add the rules that missed, and what each expected, to what hit; " \
                    "with SELECTOR, only on the nodes it matches"),
        ) do |selector|
          scoped(OPTION_MISSES) do
            @misses = true
            @misses_selector = selector.presence
          end
        end
        options.on(
          OPTION_ID,
          described("Read <selector> as a ref ID, as headings print it"),
        ) { scoped(OPTION_ID) { @id = true } }
        options.on(
          "#{OPTION_LIMIT} N",
          described("Stop the answer at N lines (default: #{LIMIT_HUMAN}, #{LIMIT_AGENT} for an agent)"),
        ) { |count| scoped(OPTION_LIMIT) { @limit = limit(count) } }
      end

      private def limit(count : String) : Int32
        count.to_i?.try { |lines| return lines if lines > 0 }

        raise LimitError.new(count)
      end

      private def max_depth(levels : String) : Int32
        levels.to_i?.try { |depth| return depth if depth > 0 }

        raise MaxDepthError.new(levels)
      end

      private def scoped(option : String, &) : Nil
        @scoped << option
        yield
      end

      private def check_choice(option : String, noun : String, value : String, choices : Array(String)) : Nil
        return if choices.includes?(value)

        raise UnknownChoiceError.new(option, noun, value, choices)
      end

      private def described(text : String) : String
        lines = [""]
        text.split(' ').each do |word|
          lines << "" if !lines.last.empty? && lines.last.size + 1 + word.size > HELP_WIDTH - HELP_COLUMN
          lines[-1] = lines.last.empty? ? word : "#{lines.last} #{word}"
        end

        lines.join('\n')
      end

      private def environment : String
        variables = {
          Workspace::ENV_LIBS          => "Search paths after --lib, split like PATH",
          Reporter::ENV_LINK_FORMAT    => "How locations link, with {host}, {path}, {line} and {column}",
          Agent::ENV_AGENT             => "1 turns --agent on, 0 keeps it off, as --human does",
          Agent::ENV_ANY_AGENT         => "Set by an agent, with its name: turns --agent on",
          Agent::ENV_AGENTS.join(", ") => "Set by those agents: turn --agent on",
          ENV_GUEST                    => "1 is --guest (not supported yet)",
          Reporter::ENV_NO_COLOR       => "Any value: no colours, as --color never",
        }

        "\nEnvironment:\n" + variables.join('\n') { |name, text| variable(name, text) }
      end

      private def variable(name : String, text : String) : String
        head = "    #{name}"
        text = described(text).gsub('\n', "\n" + " " * HELP_COLUMN)
        return "#{head}\n#{" " * HELP_COLUMN}#{text}" if head.size >= HELP_COLUMN - 1

        head.ljust(HELP_COLUMN) + text
      end
    end
  end
end
