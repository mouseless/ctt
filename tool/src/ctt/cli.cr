module Ctt
  # The command line: reads the options and arguments, then runs the command
  # its table maps the name to.
  class CLI
    EXIT_SUCCESS     = 0
    EXIT_BUILD_ERROR = 1
    EXIT_USAGE_ERROR = 2

    COMMAND_RUN     = "run"
    COMMAND_CHECK   = "check"
    COMMAND_INSPECT = "inspect"
    COMMAND_HELP    = "help"
    COMMANDS        = {COMMAND_RUN, COMMAND_CHECK, COMMAND_INSPECT, COMMAND_HELP}

    @options = Options.new
    @workspace : Workspace
    @reporter : Reporter

    def initialize(@args : Array(String), output : IO = STDOUT, errors : IO = STDERR, cwd : String = Dir.current)
      @workspace = Workspace.new(cwd)
      @reporter = Reporter.new(output, errors, @options, cwd)
    end

    def run : Int32
      @options.parse(@args)
      return help if @options.help?
      return version if @options.version?

      arguments = Arguments.new(@options)
      @options.check_mode
      return help_command(arguments) if arguments.command == COMMAND_HELP

      @options.check_output
      @reporter.document = Output::Document.new(@options.dry?) unless @options.format == Options::FORMAT_TEXT

      commands(arguments)[arguments.command].call(@workspace.project(arguments.entry, @options.libs))
    rescue error : UsageError
      @reporter.usage(error.message)
    rescue error : UnsupportedError | NoSectionError
      @reporter.fail(error.message)
    rescue error : Error
      @reporter.failed([error])
    rescue failure : Errors
      @reporter.report(failure.warnings)
      @reporter.failed(failure.errors)
    end

    private def commands(arguments : Arguments) : Hash(String, Proc(Project, Int32))
      commands = Commands.new(@reporter, Writer.new(@reporter, @workspace, @options.dry?), @workspace)
      inspect = ->(project : Project) { commands.inspect(project, arguments.question.not_nil!, @options.limit) }

      {
        COMMAND_RUN     => ->(project : Project) { commands.run(project) },
        COMMAND_CHECK   => ->(project : Project) { commands.check(project) },
        COMMAND_INSPECT => inspect,
      }
    end

    private def help_command(arguments : Arguments) : Int32
      HelpCommand.new(@reporter, @options.for_agent?).run(arguments.topic, @options.search)
    end

    private def help : Int32
      @reporter.output.puts @options.parser

      EXIT_SUCCESS
    end

    private def version : Int32
      @reporter.output.puts "cttt #{VERSION}"

      EXIT_SUCCESS
    end
  end
end
