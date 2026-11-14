require "option_parser"

module Ctt
  class CLI
    EXIT_SUCCESS     = 0
    EXIT_BUILD_ERROR = 1
    EXIT_USAGE_ERROR = 2

    MODE_DEV     = "development"
    MODE_PROD    = "production"
    MODE_ALIASES = {"dev" => MODE_DEV, "prod" => MODE_PROD}

    COMMAND_RUN     = "run"
    COMMAND_CHECK   = "check"
    COMMAND_INSPECT = "inspect"
    COMMAND_HELP    = "help"
    COMMANDS        = {COMMAND_RUN, COMMAND_CHECK, COMMAND_INSPECT, COMMAND_HELP}

    FORMAT_TEXT = "text"
    FORMAT_JSON = "json"
    FORMAT_YAML = "yaml"
    FORMAT_YML  = "yml"

    COLOR_AUTO   = "auto"
    COLOR_ALWAYS = "always"
    COLOR_NEVER  = "never"

    OPTION_DRY            = "--dry"
    OPTION_MISSES         = "--misses"
    OPTION_ID             = "--id"
    OPTION_LIMIT          = "--limit"
    OPTION_SKIP_FUNCTIONS = "--skip-functions"
    OPTION_SEARCH         = "--search"
    SCOPED_OPTIONS        = {
      OPTION_DRY            => COMMAND_RUN,
      OPTION_MISSES         => COMMAND_INSPECT,
      OPTION_ID             => COMMAND_INSPECT,
      OPTION_LIMIT          => COMMAND_INSPECT,
      OPTION_SKIP_FUNCTIONS => COMMAND_CHECK,
      OPTION_SEARCH         => COMMAND_HELP,
    }

    ENV_LINK_FORMAT = "CTT_HYPERLINK"
    ENV_LIBS        = "CTT_LIB"
    ENV_NO_COLOR    = "NO_COLOR"
    ENV_GUEST       = "CTT_GUEST"
    ENV_AGENT       = "CTT_AGENT"
    ENV_ANY_AGENT   = "AGENT"
    # The variables agents set for themselves today: Claude Code, Cursor,
    # Gemini CLI, Codex and Cline.
    ENV_AGENTS = ["CLAUDECODE", "CURSOR_AGENT", "GEMINI_CLI", "CODEX_SANDBOX", "CLINE_ACTIVE"]
    AGENT_OFF  = "0"

    HELP_WIDTH  = 80
    HELP_COLUMN = 37

    STAGE_WRITE = "write"
    FILE_MODE   = File::Permissions.new(0o666)

    @parser : OptionParser
    @document : Output::Document?

    def initialize(@args : Array(String), @output : IO = STDOUT, @errors : IO = STDERR, @cwd : String = Dir.current)
      @positionals = [] of String
      @entry = nil.as(String?)
      @command = COMMAND_RUN
      @question = nil.as(Output::Question?)
      @topic = nil.as(String?)
      @search = nil.as(String?)
      @misses = false
      @id = false
      @limit = Output::Explainer::LIMIT
      @scoped = [] of String
      @mode = MODE_DEV
      @color = nil.as(String?)
      @agent = false
      @human = false
      @help = false
      @libs = [] of String
      @timings = false
      @dry = false
      @format = nil.as(String?)
      @unsupported = [] of String
      @parser = build_parser
    end

    def run : Int32
      @parser.parse(@args)
      return help if @help

      arrange
      @mode = MODE_ALIASES[@mode]? || @mode
      check_choice("--mode", "mode", @mode, [MODE_DEV, MODE_PROD])
      apply_agent
      return help_command if @command == COMMAND_HELP

      check_choice("--color", "setting", color, [COLOR_AUTO, COLOR_ALWAYS, COLOR_NEVER])
      @format = FORMAT_YAML if @format == FORMAT_YML
      check_choice("--format", "format", format, [FORMAT_TEXT, FORMAT_JSON, FORMAT_YAML])
      @unsupported << ENV_GUEST if ENV[ENV_GUEST]?.presence
      raise UnsupportedError.new(@unsupported.first) unless @unsupported.empty?

      @document = Output::Document.new(@dry) unless format == FORMAT_TEXT

      dispatch(project)
    rescue error : UsageError
      usage(error.message)
    rescue error : UnsupportedError
      fail(error.message)
    rescue error : Error
      @document.try do |document|
        document.diagnostic(error.diagnostic)
        print(document)

        return EXIT_BUILD_ERROR
      end

      fail(error.diagnostic.render(paint(@errors)))
    rescue failure : Errors
      @document.try do |document|
        failure.errors.each { |error| document.diagnostic(error.diagnostic) }
        print(document)

        return EXIT_BUILD_ERROR
      end

      fail(failure.errors.join('\n', &.diagnostic.render(paint(@errors))))
    end

    private def build_parser : OptionParser
      OptionParser.new do |options|
        options.banner = "Usage: cttt [<entry>] [run] [options]\n" +
                         "       cttt [<entry>] inspect <pass> <selector> [options]\n" +
                         "       cttt [<entry>] check [options]\n" +
                         "       cttt help [<topic>]\n" +
                         "The entry is a sheet, or a folder with #{Project::ENTRY}; the current folder\n" +
                         "by default.\n\n" +
                         "Every command:"
        options.on(
          "--lib DIR",
          described("Search DIR for imports and src paths not starting with ./, ../ or /; repeats, before #{ENV_LIBS}"),
        ) { |dir| @libs << dir }
        options.on(
          "--mode development|production",
          described("Production fails on warnings; dev and prod for short (default: development)"),
        ) { |mode| @mode = mode }
        options.on(
          "--format text|json|yaml",
          described("Text, or one document with files, dry, diagnostics and answers; yml for yaml (default: text)"),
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
          "--functions COMMAND",
          described("Start COMMAND as the plugin serving functions (not supported yet)"),
        ) { @unsupported << "--functions" }
        options.on(
          "--guest",
          described("Take functions from the parent process, as #{ENV_GUEST}=1 does (not supported yet)"),
        ) { @unsupported << "--guest" }
        options.on(
          "--timeout MS",
          described("The plugin's limit per answer, 500 by default (not supported yet)"),
        ) { @unsupported << "--timeout" }
        options.on("-h", "--help", described("Show this help")) { @help = true }
        options.separator("\n#{COMMAND_RUN}:")
        options.on(
          OPTION_DRY,
          described("Run in full but write nothing; say what would be written"),
        ) { scoped(OPTION_DRY) { @dry = true } }
        options.separator("\n#{COMMAND_INSPECT}:")
        options.on(
          OPTION_MISSES,
          described("Add the rules that missed, and what each expected, to what hit"),
        ) { scoped(OPTION_MISSES) { @misses = true } }
        options.on(
          OPTION_ID,
          described("Read <selector> as a ref ID, as headings print it"),
        ) { scoped(OPTION_ID) { @id = true } }
        options.on(
          "#{OPTION_LIMIT} N",
          described("Stop the answer at N lines (default: #{Output::Explainer::LIMIT})"),
        ) { |count| scoped(OPTION_LIMIT) { @limit = limit(count) } }
        options.separator("\n#{COMMAND_CHECK}:")
        options.on(
          OPTION_SKIP_FUNCTIONS,
          described("Leave function names unchecked (not supported yet)"),
        ) { scoped(OPTION_SKIP_FUNCTIONS) { @unsupported << OPTION_SKIP_FUNCTIONS } }
        options.separator("\n#{COMMAND_HELP}:")
        options.on(
          "#{OPTION_SEARCH} WORDS",
          described("Print only the sections holding every word"),
        ) { |words| scoped(OPTION_SEARCH) { @search = words } }
        options.separator(environment)
        options.invalid_option { |option| raise UnknownOptionError.new(option) }
        options.missing_option { |option| raise MissingValueError.new(option) }
        options.unknown_args { |before_dash, after_dash| @positionals.concat(before_dash + after_dash) }
      end
    end

    # A help description broken into lines that fit the help's width;
    # OptionParser puts the later ones under the description column.
    private def described(text : String) : String
      lines = [""]
      text.split(' ').each do |word|
        lines << "" if !lines.last.empty? && lines.last.size + 1 + word.size > HELP_WIDTH - HELP_COLUMN
        lines[-1] = lines.last.empty? ? word : "#{lines.last} #{word}"
      end

      lines.join('\n')
    end

    # The variables cttt reads, after the options, as a man page's
    # ENVIRONMENT section.
    private def environment : String
      variables = {
        ENV_LIBS              => "Search paths after --lib, split like PATH",
        ENV_LINK_FORMAT       => "How locations link, with {host}, {path}, {line} and {column}",
        ENV_AGENT             => "1 turns --agent on, 0 keeps it off, as --human does",
        ENV_ANY_AGENT         => "Set by an agent, with its name: turns --agent on",
        ENV_AGENTS.join(", ") => "Set by those agents: turn --agent on",
        ENV_GUEST             => "1 is --guest (not supported yet)",
        ENV_NO_COLOR          => "Any value: no colours, as --color never",
      }

      "\nEnvironment:\n" + variables.join('\n') { |name, text| variable(name, text) }
    end

    # Laid out as OptionParser lays out an option.
    private def variable(name : String, text : String) : String
      head = "    #{name}"
      text = described(text).gsub('\n', "\n" + " " * HELP_COLUMN)
      return "#{head}\n#{" " * HELP_COLUMN}#{text}" if head.size >= HELP_COLUMN - 1

      head.ljust(HELP_COLUMN) + text
    end

    # An option only one command takes, recorded so another command can
    # refuse it.
    private def limit(count : String) : Int32
      count.to_i?.try { |lines| return lines if lines > 0 }

      raise LimitError.new(count)
    end

    private def scoped(option : String, &) : Nil
      @scoped << option
      yield
    end

    # `[<entry>] [<command>] [<arguments>]`: a command's name always
    # reads as the command; anything else before it is the entry.
    private def arrange : Nil
      rest = @positionals.dup
      @entry = rest.shift unless rest.empty? || COMMANDS.includes?(rest.first)
      @command = rest.shift if COMMANDS.includes?(rest.first?)
      reject_foreign
      case @command
      when COMMAND_INSPECT then inspect_arguments(rest)
      when COMMAND_HELP    then help_arguments(rest)
      else                      reject_extra(rest)
      end
    end

    # `[<topic>]`: one of the docs cttt carries; under an agent, only one
    # with an agent version.
    private def help_arguments(rest : Array(String)) : Nil
      raise HelpArgumentsError.new(rest.size) if rest.size > 1

      return unless name = rest.first?

      topic = Help.find(name)
      raise UnknownTopicError.new(name, Help.names(for_agent?)) unless topic && (for_agent? || topic.human)
      raise PeopleTopicError.new(name) if for_agent? && !topic.agent

      @topic = name
    end

    # An option another command owns is unknown to this one.
    private def reject_foreign : Nil
      foreign = @scoped.find { |option| SCOPED_OPTIONS[option] != @command }
      raise UnknownOptionError.new(foreign) if foreign
    end

    # `<target> <selector>`, its `::x` naming an attribute, or a rule's
    # location in place of the selector.
    private def inspect_arguments(rest : Array(String)) : Nil
      raise InspectTargetError.new if rest.empty?

      target = rest.shift
      raise InspectTargetFirstError.new unless Transforming::Result::TARGETS.includes?(target)
      raise InspectSelectorError.new(target) if rest.empty?
      raise InspectArgumentsError.new(rest.size + 1) if rest.size > 1

      @question = Output::Question.new(target, rest[0], @id, @misses)
    end

    private def reject_extra(rest : Array(String)) : Nil
      return if rest.empty?

      raise EntryAfterCommandError.new(rest.first, @command) if @entry.nil? && rest.size == 1

      raise EntryCountError.new(rest.size + 1)
    end

    # `--agent`'s preset fills in what the command line didn't say: YAML,
    # the cheapest to read, and no colour codes.
    private def apply_agent : Nil
      return unless for_agent?

      @format ||= FORMAT_YAML
      @color ||= COLOR_NEVER
    end

    # For an agent, unless `--human` says a person reads it.
    private def for_agent? : Bool
      !@human && (@agent || agent?)
    end

    # Under an agent: CTT_AGENT=1, the `AGENT` variable an agent sets with its
    # name (the agents.md proposal), or an agent's own variable. CTT_AGENT=0
    # says no.
    private def agent? : Bool
      setting = ENV[ENV_AGENT]?.presence
      return setting != AGENT_OFF if setting

      ([ENV_ANY_AGENT] + ENV_AGENTS).any? { |name| ENV[name]?.presence }
    end

    private def format : String
      @format || FORMAT_TEXT
    end

    private def color : String
      @color || COLOR_AUTO
    end

    private def check_choice(option : String, noun : String, value : String, choices : Array(String)) : Nil
      return if choices.includes?(value)

      raise UnknownChoiceError.new(option, noun, value, choices)
    end

    # Styled when the stream is a terminal that isn't dumb and NO_COLOR is
    # unset, or when --color says so.
    private def paint(io : IO) : Output::Paint
      enabled = case color
                when COLOR_ALWAYS then true
                when COLOR_NEVER  then false
                else                   io.tty? && ENV["TERM"]? != "dumb" && !ENV.has_key?(ENV_NO_COLOR)
                end

      Output::Paint.new(enabled, Path[@cwd], ENV[ENV_LINK_FORMAT]? || Output::Paint::DEFAULT_LINK)
    end

    # A folder means its entry sheet; none means the current one.
    private def project : Project
      given = @entry
      entry = resolve(given || ".")
      folder = Dir.exists?(entry)
      entry = Project.entry_in(entry) if folder
      unless File.file?(entry)
        raise NoEntryError.new unless given

        raise folder ? NoEntryInFolderError.new(given) : NoSheetError.new(given)
      end

      Project.new(entry, search_paths)
    end

    # Every --lib in order, then CTT_LIB, relative to the working folder.
    private def search_paths : Array(Path)
      dirs = @libs + (ENV[ENV_LIBS]?.try(&.split(Process::PATH_DELIMITER, remove_empty: true)) || [] of String)

      dirs.map { |dir| Path[resolve(dir)].expand }
    end

    # Each command runs the stages it needs, and stops there.
    private def dispatch(project : Project) : Int32
      case @command
      when COMMAND_CHECK   then check_command(project)
      when COMMAND_INSPECT then inspect_command(project)
      else                      run_command(project)
      end
    end

    # Parse, prepare, run, write.
    private def run_command(project : Project) : Int32
      started = Time.instant
      prepared = prepare(project) || return failure
      result = project.run(prepared)
      written = Time.instant
      write(result, prepared.exports.entries)
      @errors.puts timings(project.timings.merge({STAGE_WRITE => Time.instant - written})) if @timings
      @document.try { |document| return finish(document, EXIT_SUCCESS) }

      @errors.puts summary(prepared.sheet_count, prepared.exports.entries.size, Time.instant - started)

      EXIT_SUCCESS
    end

    # Parse and prepare, without the tree: nothing runs or is written.
    private def check_command(project : Project) : Int32
      started = Time.instant
      prepared = prepare(project, with_tree: false) || return failure
      @errors.puts timings(project.timings) if @timings
      @document.try { |document| return finish(document, EXIT_SUCCESS) }

      checked = paint(@errors).style("checked", :green, bold: true)
      took = paint(@errors).gray("in #{milliseconds(Time.instant - started)}")
      @errors.puts "#{checked} #{count(prepared.sheet_count, "sheet")} #{took}"

      EXIT_SUCCESS
    end

    # Parse, prepare, and run with the trace; nothing is written.
    private def inspect_command(project : Project) : Int32
      prepared = prepare(project) || return failure
      result = project.run(prepared, traced: true)
      @errors.puts timings(project.timings) if @timings
      answer = result.inspect(@question.not_nil!, @limit)
      @document.try do |document|
        document.answer(answer)

        return finish(document, EXIT_SUCCESS)
      end

      @output.puts Output::AnswerText.new(paint(@output)).render(answer)

      EXIT_SUCCESS
    end

    # Prepare, reporting warnings; nil when they fail the build, in prod.
    private def prepare(project : Project, with_tree : Bool = true) : Prepared?
      prepared = project.prepare(@cwd, with_tree: with_tree)

      prepared if report(prepared.program.warnings)
    end

    private def failure : Int32
      @document.try { |document| return finish(document, EXIT_BUILD_ERROR) }

      EXIT_BUILD_ERROR
    end

    # "parse 0.4 ms, prepare 0.3 ms, run 0.1 ms, write 0.2 ms"
    private def timings(stages : Hash(String, Time::Span)) : String
      paint(@errors).gray(stages.join(", ") { |stage, span| "#{stage} #{milliseconds(span)}" })
    end

    private def milliseconds(span : Time::Span) : String
      "#{"%.1f" % span.total_milliseconds} ms"
    end

    private def summary(sheets : Int32, files : Int32, elapsed : Time::Span) : String
      paint = paint(@errors)
      took = "in #{milliseconds(elapsed)}"
      took += "; nothing exported (#{Parsing::SheetParser::EXPORT} adds #{Transforming::Result::SOURCE})" if files.zero?

      ran = paint.style("ran", :green, bold: true)
      "#{ran} #{count(sheets, "sheet")} into #{count(files, "file")} #{paint.gray(took)}"
    end

    private def count(number : Int32, noun : String) : String
      "#{number} #{noun}#{number == 1 ? "" : "s"}"
    end

    # Prints warnings, or puts them in the JSON document; in prod they are
    # errors, and the run stops.
    private def report(warnings : Array(Diagnostics::Diagnostic)) : Bool
      prod = @mode == MODE_PROD
      warnings.each do |warning|
        shown = prod ? warning.copy_with(severity: Diagnostics::Diagnostic::ERROR) : warning
        next @document.try(&.diagnostic(shown)) if @document

        @errors.puts shown.render(paint(@errors))
      end

      !prod || warnings.empty?
    end

    # The document as JSON or YAML, lean under an agent.
    private def print(document : Output::Document) : Nil
      data = JSON.parse(document.to_json)
      data = Output::Document.lean(data) if for_agent?
      @output.puts format == FORMAT_YAML ? Output::Yaml.render(data) : data.to_json
    end

    private def finish(document : Output::Document, code : Int32) : Int32
      print(document)

      code
    end

    # Each export to its file, said on stdout, or in the JSON document.
    private def write(result : Transforming::Result, entries : Array(Loading::Exports::Entry)) : Nil
      entries.each do |entry|
        content = result.export(entry.tree).not_nil!
        path = entry.path.to_s
        write_file(path, content.to_pretty_json + "\n", entry.position) unless @dry
        if document = @document
          document.file(shown(path))
          next
        end

        paint = paint(@output)
        written = paint.style(@dry ? "would write" : "wrote", :green)
        @output.puts "#{written} #{paint.link(shown(path), shown(path), nil, nil)}"
      end
    end

    # A failure points at the export naming the file.
    private def write_file(path : String, text : String, at : Position) : Nil
      Dir.mkdir_p(File.dirname(path))
      File.write(path, text, perm: FILE_MODE)
    rescue error : File::Error
      raise WriteFailedError.new(at, shown(path), error.os_error.try(&.message) || error.message.to_s)
    end

    private def help : Int32
      @output.puts @parser

      EXIT_SUCCESS
    end

    # A doc, the agent's version under an agent, styled as --color says; with
    # --search, only the sections holding every word.
    private def help_command : Int32
      help = Help.new(for_agent?, paint(@output))
      words = @search
      return search(help, words) if words

      @output.print help.render(@topic)

      EXIT_SUCCESS
    end

    # Only the sections holding every word, or an error naming the words.
    private def search(help : Help, words : String) : Int32
      found = help.search(words, @topic)
      unless found
        @errors.puts NoSectionError.new(words).message

        return EXIT_BUILD_ERROR
      end

      @output.print found

      EXIT_SUCCESS
    end

    # A usage error's message, then the usage for a person; an agent gets the
    # message alone.
    private def usage(message : String?) : Int32
      @errors.puts message
      @errors.puts @parser unless for_agent?

      EXIT_USAGE_ERROR
    end

    private def fail(message : String?) : Int32
      @errors.puts message

      EXIT_BUILD_ERROR
    end

    private def resolve(path : String) : String
      Path[path].absolute? ? path : (Path[@cwd] / path).to_s
    end

    private def shown(path : String) : String
      Path[path].relative_to(@cwd).to_posix.to_s
    end
  end
end
