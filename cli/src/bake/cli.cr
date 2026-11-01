require "option_parser"

module Bake
  class CLI
    EXIT_SUCCESS     = 0
    EXIT_BAKE_ERROR  = 1
    EXIT_USAGE_ERROR = 2

    MODE_DEV  = "dev"
    MODE_PROD = "prod"

    COMMAND_RUN     = "run"
    COMMAND_CHECK   = "check"
    COMMAND_INSPECT = "inspect"
    COMMANDS        = {COMMAND_RUN, COMMAND_CHECK, COMMAND_INSPECT}

    FORMAT_TEXT = "text"
    FORMAT_JSON = "json"
    FORMAT_YAML = "yaml"
    FORMAT_YML  = "yml"

    COLOR_AUTO   = "auto"
    COLOR_ALWAYS = "always"
    COLOR_NEVER  = "never"

    OPTION_DRY            = "--dry"
    OPTION_WHY            = "--why"
    OPTION_WHY_NOT        = "--why-not"
    OPTION_ID             = "--id"
    OPTION_SKIP_FUNCTIONS = "--skip-functions"
    SCOPED_OPTIONS        = {
      OPTION_DRY            => COMMAND_RUN,
      OPTION_WHY            => COMMAND_INSPECT,
      OPTION_WHY_NOT        => COMMAND_INSPECT,
      OPTION_ID             => COMMAND_INSPECT,
      OPTION_SKIP_FUNCTIONS => COMMAND_CHECK,
    }

    ENV_LINK_FORMAT = "BAKE_HYPERLINK"
    ENV_LIBS        = "BAKE_LIB"
    ENV_GUEST       = "BAKE_GUEST"

    STAGE_WRITE = "write"
    FILE_MODE   = File::Permissions.new(0o666)

    class UsageError < Exception; end

    @parser : OptionParser
    @document : Output::Document?

    def initialize(@args : Array(String), @output : IO = STDOUT, @errors : IO = STDERR, @cwd : String = Dir.current)
      @positionals = [] of String
      @entry = nil.as(String?)
      @command = COMMAND_RUN
      @target = nil.as(String?)
      @subject = nil.as(String?)
      @why = false
      @why_not = false
      @id = false
      @scoped = [] of String
      @mode = MODE_DEV
      @color = COLOR_AUTO
      @help = false
      @libs = [] of String
      @timings = false
      @dry = false
      @format = FORMAT_TEXT
      @unsupported = [] of String
      @parser = build_parser
    end

    def run : Int32
      @parser.parse(@args)
      return help if @help

      arrange
      check_choice("--mode", "mode", @mode, [MODE_DEV, MODE_PROD])
      check_choice("--color", "setting", @color, [COLOR_AUTO, COLOR_ALWAYS, COLOR_NEVER])
      @format = FORMAT_YAML if @format == FORMAT_YML
      check_choice("--format", "format", @format, [FORMAT_TEXT, FORMAT_JSON, FORMAT_YAML])
      @unsupported << ENV_GUEST if ENV[ENV_GUEST]?.presence
      @unsupported << COMMAND_CHECK if @command == COMMAND_CHECK
      return fail("error: '#{@unsupported.first}' is not supported yet") unless @unsupported.empty?

      @document = Output::Document.new(@dry) unless @format == FORMAT_TEXT

      bake(project)
    rescue error : UsageError
      usage(error.message)
    rescue error : Error
      @document.try do |document|
        document.diagnostic(error.diagnostic)
        print(document)

        return EXIT_BAKE_ERROR
      end

      fail(error.diagnostic.render(paint(@errors)))
    rescue error : NotImplementedError
      fail("not implemented yet: #{error.message.try(&.lchop("Not Implemented: "))}")
    end

    private def build_parser : OptionParser
      OptionParser.new do |options|
        options.banner = "Usage: bake [<entry>] [run] [options]\n" +
                         "       bake [<entry>] inspect <target> [<name>] [--id] [--why] [--why-not] [options]\n" +
                         "       bake [<entry>] check [options] (not supported yet)\n" +
                         "The entry is a sheet, or a folder with #{Project::ENTRY}; the current folder by default.\n\n" +
                         "Every command:"
        options.on("--lib DIR", "Search DIR for imports and src paths not starting with ./, ../ or /; repeats, before #{ENV_LIBS}") { |dir| @libs << dir }
        options.on("--mode MODE", "dev (default) reports warnings, prod fails on them") { |mode| @mode = mode }
        options.on("--format FORMAT", "Print text (default), or one json or yaml (yml) document with files, dry, diagnostics and answers") { |format| @format = format }
        options.on("--color WHEN", "Style output: auto (default, on a terminal), always or never") { |color| @color = color }
        options.on("--timings", "Print each stage's time on stderr: parse, prepare, run, write") { @timings = true }
        options.on("--functions COMMAND", "Start COMMAND as the plugin serving functions (not supported yet)") { @unsupported << "--functions" }
        options.on("--guest", "Take functions from the parent process, as #{ENV_GUEST}=1 does (not supported yet)") { @unsupported << "--guest" }
        options.on("--timeout MS", "The plugin's limit per answer, 500 by default (not supported yet)") { @unsupported << "--timeout" }
        options.on("-h", "--help", "Show this help") { @help = true }
        options.separator("\n#{COMMAND_RUN}:")
        options.on(OPTION_DRY, "Run in full but write nothing; say what would be written") { scoped(OPTION_DRY) { @dry = true } }
        options.separator("\n#{COMMAND_INSPECT}:")
        options.on(OPTION_WHY, "Each value's history on the members <target> names, or only <name>'s") { scoped(OPTION_WHY) { @why = true } }
        options.on(OPTION_WHY_NOT, "Why those members didn't get <name>, or every rule that misses them") { scoped(OPTION_WHY_NOT) { @why_not = true } }
        options.on(OPTION_ID, "Read <target> as a full id, as headings print it, not a selector") { scoped(OPTION_ID) { @id = true } }
        options.separator("\n#{COMMAND_CHECK}:")
        options.on(OPTION_SKIP_FUNCTIONS, "Leave function names unchecked (not supported yet)") { scoped(OPTION_SKIP_FUNCTIONS) { @unsupported << OPTION_SKIP_FUNCTIONS } }
        options.invalid_option { |option| raise UsageError.new("Unknown option: #{option}") }
        options.missing_option { |option| raise UsageError.new("Missing value for #{option}") }
        options.unknown_args { |before_dash, after_dash| @positionals.concat(before_dash + after_dash) }
      end
    end

    # An option only one command takes, recorded so another command can
    # refuse it.
    private def scoped(option : String, &) : Nil
      @scoped << option
      yield
    end

    # `[<entry>] [<command>] [<target> [<name>]]`: a command's name always
    # reads as the command; anything else before it is the entry.
    private def arrange : Nil
      rest = @positionals.dup
      @entry = rest.shift unless rest.empty? || COMMANDS.includes?(rest.first)
      @command = rest.shift if COMMANDS.includes?(rest.first?)
      reject_foreign
      @command == COMMAND_INSPECT ? inspect_arguments(rest) : reject_extra(rest)
    end

    # An option another command owns is unknown to this one.
    private def reject_foreign : Nil
      foreign = @scoped.find { |option| SCOPED_OPTIONS[option] != @command }
      raise UsageError.new("Unknown option: #{foreign}") if foreign
    end

    private def inspect_arguments(rest : Array(String)) : Nil
      raise UsageError.new("inspect needs a target, as in bake inspect ':type#order' #{OPTION_WHY}") if rest.empty?
      raise UsageError.new("inspect takes a target and a name, not #{rest.size} arguments") if rest.size > 2
      raise UsageError.new("inspect needs #{OPTION_WHY}, #{OPTION_WHY_NOT} or both") unless @why || @why_not

      @target, @subject = rest[0], rest[1]?
    end

    private def reject_extra(rest : Array(String)) : Nil
      return if rest.empty?
      raise UsageError.new("Put the entry sheet before the command: bake #{rest.first} #{@command}") if @entry.nil? && rest.size == 1

      raise UsageError.new("Pass one entry sheet, not #{rest.size + 1}")
    end

    private def check_choice(option : String, noun : String, value : String, choices : Array(String)) : Nil
      return if choices.includes?(value)

      raise UsageError.new("#{option}: unknown #{noun} '#{value}'; use #{choices[...-1].join(", ")} or #{choices.last}")
    end

    # Styled when the stream is a terminal that isn't dumb and NO_COLOR is
    # unset, or when --color says so.
    private def paint(io : IO) : Output::Paint
      enabled = case @color
                when COLOR_ALWAYS then true
                when COLOR_NEVER  then false
                else                   io.tty? && ENV["TERM"]? != "dumb" && !ENV.has_key?("NO_COLOR")
                end

      Output::Paint.new(enabled, Path[@cwd], ENV[ENV_LINK_FORMAT]? || Output::Paint::DEFAULT_LINK)
    end

    # A folder means its main.bake; none means the current one.
    private def project : Project
      given = @entry
      entry = resolve(given || ".")
      folder = Dir.exists?(entry)
      entry = File.join(entry, Project::ENTRY) if folder
      unless File.file?(entry)
        raise UsageError.new("No #{Project::ENTRY} here; pass an entry sheet") unless given
        raise UsageError.new(folder ? "No #{Project::ENTRY} in '#{given}'" : "No sheet '#{given}'")
      end

      Project.new(entry, search_paths)
    end

    # Every --lib in order, then BAKE_LIB, relative to the working folder.
    private def search_paths : Array(Path)
      dirs = @libs + (ENV[ENV_LIBS]?.try(&.split(Process::PATH_DELIMITER, remove_empty: true)) || [] of String)

      dirs.map { |dir| Path[resolve(dir)].expand }
    end

    private def bake(project : Project) : Int32
      started = Time.instant
      prepared = project.prepare(@cwd)
      unless report(prepared.program.warnings)
        @document.try { |document| return finish(document, EXIT_BAKE_ERROR) }

        return EXIT_BAKE_ERROR
      end

      result = project.run(prepared, traced: @command == COMMAND_INSPECT)
      return inspect(result) if @command == COMMAND_INSPECT

      written = Time.instant
      write(result, prepared.exports.paths)
      @errors.puts timings(project.timings.merge({STAGE_WRITE => Time.instant - written})) if @timings
      @document.try { |document| return finish(document, EXIT_SUCCESS) }

      @errors.puts summary(prepared.sheet_count, prepared.exports.paths.size, Time.instant - started)

      EXIT_SUCCESS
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
      took += "; nothing exported (export adds #{Baking::Result::EXPORTS.join(", ")})" if files.zero?

      "#{paint.style("baked", :green, bold: true)} #{count(sheets, "sheet")} into #{count(files, "file")} #{paint.gray(took)}"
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

    # `--why`'s answer first, then `--why-not`'s; never writes.
    private def inspect(result : Baking::Result) : Int32
      target = @target.not_nil!
      answers = [] of Output::Answer
      answers << result.ask_why(target, @subject, id: @id) if @why
      answers << result.ask_why_not(target, @subject, id: @id) if @why_not
      @document.try do |document|
        answers.each { |answer| document.answer(answer) }

        return finish(document, EXIT_SUCCESS)
      end

      text = Output::AnswerText.new(paint(@output))
      @output.puts answers.join("\n\n") { |answer| text.render(answer) }

      EXIT_SUCCESS
    end

    private def print(document : Output::Document) : Nil
      json = document.to_json
      @output.puts @format == FORMAT_YAML ? Output::Yaml.render(JSON.parse(json)) : json
    end

    private def finish(document : Output::Document, code : Int32) : Int32
      print(document)

      code
    end

    # Each export to its file, said on stdout, or in the JSON document.
    private def write(result : Baking::Result, paths : Hash(String, Path)) : Nil
      paths.each do |name, target|
        content = result.export(name) || raise NotImplementedError.new("export #{name}")
        path = target.to_s
        write_file(path, content.to_pretty_json + "\n") unless @dry
        if document = @document
          document.file(shown(path))
          next
        end

        paint = paint(@output)
        @output.puts "#{paint.style(@dry ? "would write" : "wrote", :green)} #{paint.link(shown(path), shown(path), nil, nil)}"
      end
    end

    private def write_file(path : String, text : String) : Nil
      Dir.mkdir_p(File.dirname(path))
      File.write(path, text, perm: FILE_MODE)
    rescue error : File::Error
      raise Error.new(Diagnostics::Diagnostic.new(shown(path), nil, nil, Diagnostics::Diagnostic::ERROR, "can't write the file: #{error.os_error.try(&.message) || error.message}"))
    end

    private def help : Int32
      @output.puts @parser

      EXIT_SUCCESS
    end

    private def usage(message : String?) : Int32
      @errors.puts message
      @errors.puts @parser

      EXIT_USAGE_ERROR
    end

    private def fail(message : String?) : Int32
      @errors.puts message

      EXIT_BAKE_ERROR
    end

    private def resolve(path : String) : String
      Path[path].absolute? ? path : (Path[@cwd] / path).to_s
    end

    private def shown(path : String) : String
      Path[path].relative_to(@cwd).to_posix.to_s
    end
  end
end
