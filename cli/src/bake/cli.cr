require "option_parser"

module Bake
  class CLI
    EXIT_SUCCESS     = 0
    EXIT_BAKE_ERROR  = 1
    EXIT_USAGE_ERROR = 2

    MODE_DEV  = "dev"
    MODE_PROD = "prod"

    COMMAND_RUN = "run"

    FORMAT_TEXT = "text"
    FORMAT_JSON = "json"

    COLOR_AUTO   = "auto"
    COLOR_ALWAYS = "always"
    COLOR_NEVER  = "never"

    OPTION_WHY_NOT    = "--why-not"
    OPTION_EVERY_MISS = "--show-every-miss"

    ENV_LINK_FORMAT = "BAKE_HYPERLINK"
    ENV_LIBS        = "BAKE_LIB"
    ENV_GUEST       = "BAKE_GUEST"

    STAGE_WRITE = "write"
    FILE_MODE   = File::Permissions.new(0o666)
    SUBJECT     = /\A[a-z][a-z0-9]*(?:-[a-z0-9]+)*(?:\.[a-z][a-z0-9]*(?:-[a-z0-9]+)*)?\z/

    class UsageError < Exception; end

    @parser : OptionParser
    @document : Output::JsonDocument?

    def initialize(@args : Array(String), @output : IO = STDOUT, @errors : IO = STDERR, @cwd : String = Dir.current)
      @entries = [] of String
      @questions = [] of {String, String, String?}
      @subjects = [] of String?
      @every_miss = false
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
      @parser.parse(take_subjects(take_command(@args)))
      return help if @help

      check_subjects
      check_choice("--mode", "mode", @mode, [MODE_DEV, MODE_PROD])
      check_choice("--color", "setting", @color, [COLOR_AUTO, COLOR_ALWAYS, COLOR_NEVER])
      check_choice("--format", "format", @format, [FORMAT_TEXT, FORMAT_JSON])
      @unsupported << ENV_GUEST if ENV[ENV_GUEST]?.presence
      return fail("error: '#{@unsupported.first}' is not supported yet") unless @unsupported.empty?

      @document = Output::JsonDocument.new(@dry) if @format == FORMAT_JSON

      bake(project)
    rescue error : UsageError
      usage(error.message)
    rescue error : Error
      @document.try do |document|
        document.diagnostic(error.diagnostic)
        @output.puts document.to_json

        return EXIT_BAKE_ERROR
      end

      fail(error.diagnostic.render(paint(@errors)))
    rescue error : NotImplementedError
      fail("not implemented yet: #{error.message.try(&.lchop("Not Implemented: "))}")
    end

    private def build_parser : OptionParser
      OptionParser.new do |options|
        options.banner = "Usage: bake [run] [<entry.bake>] [--mode dev|prod] [--color auto|always|never] [--lib <dir>]... [--timings] [--dry] [--why <selector>] [--why-not <selector> <name>]\n" +
                         "Bakes the entry sheet, #{Project::ENTRY} by default, and every sheet it imports."
        options.on("--why SELECTOR", "Explain what set each value of the nodes the selector matches; writes no files") do |selector|
          @questions << {Baking::Result::WHY, selector, nil}
        end

        options.on("#{OPTION_WHY_NOT} SELECTOR", "Followed by a NAME: why the nodes the selector matches didn't get it, from the rules adding it that miss them; writes no files") do |selector|
          @questions << {Baking::Result::WHY_NOT, selector, @subjects.shift?}
        end

        options.on(OPTION_EVERY_MISS, "Let #{OPTION_WHY_NOT} without a NAME list every rule that misses") do
          @every_miss = true
        end

        options.on("--lib DIR", "Search DIR for imports and src paths not starting with ./, ../ or /; repeats, before #{ENV_LIBS}") { |dir| @libs << dir }
        options.on("--dry", "Run in full but write nothing; say what would be written") { @dry = true }
        options.on("--timings", "Print each stage's time on stderr: parse, prepare, run, write") { @timings = true }
        options.on("--mode MODE", "dev (default) reports warnings, prod fails on them") { |mode| @mode = mode }
        options.on("--format FORMAT", "Print text (default) or one JSON document") { |format| @format = format }
        options.on("--color WHEN", "Style output: auto (default, on a terminal), always or never") { |color| @color = color }
        options.on("--functions COMMAND", "Start COMMAND as the plugin serving functions (not supported yet)") { @unsupported << "--functions" }
        options.on("--guest", "Take functions from the parent process, as #{ENV_GUEST}=1 does (not supported yet)") { @unsupported << "--guest" }
        options.on("--timeout MS", "The plugin's limit per answer, 500 by default (not supported yet)") { @unsupported << "--timeout" }
        options.on("--skip-functions", "With check, leave function names unchecked (not supported yet)") { @unsupported << "--skip-functions" }
        options.on("-h", "--help", "Show this help") { @help = true }
        options.invalid_option { |option| raise UsageError.new("Unknown option: #{option}") }
        options.missing_option { |option| raise UsageError.new("Missing value for #{option}") }
        options.unknown_args { |before_dash, after_dash| @entries.concat(before_dash + after_dash) }
      end
    end

    # `bake` means `bake run`, the only command so far.
    private def take_command(args : Array(String)) : Array(String)
      args.first? == COMMAND_RUN ? args[1..] : args
    end

    # `--why-not` takes a second value, the name it asks about, which
    # OptionParser can't; it's taken out here, in order. A bare kebab name
    # can't be mistaken for the entry sheet.
    private def take_subjects(args : Array(String)) : Array(String)
      rest = [] of String
      index = 0
      while index < args.size
        rest << args[index]
        if args[index] == OPTION_WHY_NOT && (selector = args[index + 1]?)
          rest << selector
          subject = args[index + 2]?.try { |arg| arg if arg.matches?(SUBJECT) }
          @subjects << subject
          index += subject ? 2 : 1
        end

        index += 1
      end

      rest
    end

    private def check_subjects : Nil
      return if @every_miss || @questions.none? { |flag, _, subject| flag == Baking::Result::WHY_NOT && subject.nil? }

      raise UsageError.new("#{OPTION_WHY_NOT}: name what it should have got, as in #{OPTION_WHY_NOT} ':method#approve' dangerous, or pass #{OPTION_EVERY_MISS}")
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

    private def project : Project
      raise UsageError.new("Pass one entry sheet, not #{@entries.size}") if @entries.size > 1

      entry = resolve(@entries.first? || Project::ENTRY)
      unless File.file?(entry)
        raise UsageError.new(@entries.empty? ? "No #{Project::ENTRY} here; pass an entry sheet" : "No sheet '#{@entries.first}'")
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

      result = project.run(prepared, traced: !@questions.empty?)
      @document.try do |document|
        @questions.each { |flag, selector, subject| document.answer(ask(result, flag, selector, subject)) }
        return finish(document, EXIT_SUCCESS) unless @questions.empty?
      end

      unless @questions.empty?
        @output.puts @questions.map { |flag, selector, subject| answer(result, flag, selector, subject) }.join("\n\n")

        return EXIT_SUCCESS
      end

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

    private def ask(result : Baking::Result, flag : String, selector : String, subject : String?) : Output::Answer
      flag == Baking::Result::WHY ? result.ask_why(selector) : result.ask_why_not(selector, subject)
    end

    private def answer(result : Baking::Result, flag : String, selector : String, subject : String?) : String
      paint = paint(@output)
      flag == Baking::Result::WHY ? result.why(selector, paint) : result.why_not(selector, subject, paint)
    end

    private def finish(document : Output::JsonDocument, code : Int32) : Int32
      @output.puts document.to_json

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
