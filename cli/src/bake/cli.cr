require "option_parser"

module Bake
  class CLI
    SUCCESS     = 0
    BAKE_ERROR  = 1
    USAGE_ERROR = 2
    DEFAULT_OUT = ".baked"
    FILE_MODE   = File::Permissions.new(0o666)

    class UsageError < Exception; end

    @parser : OptionParser

    def initialize(@args : Array(String), @output : IO = STDOUT, @errors : IO = STDERR, @cwd : String = Dir.current)
      @rules = [] of String
      @model = nil.as(String?)
      @out_dir = nil.as(String?)
      @emit = nil.as(Set(String)?)
      @questions = [] of Tuple(String, String)
      @help = false
      @parser = build_parser
    end

    def run : Int32
      @parser.parse(@args.dup)
      return help if @help

      bake(project)
    rescue error : UsageError | ArgumentError | File::NotFoundError
      usage(error.message)
    rescue error : Error
      fail(error.message)
    rescue error : NotImplementedError
      fail("not implemented yet: #{error.message.try(&.lchop("Not Implemented: "))}")
    end

    private def build_parser : OptionParser
      OptionParser.new do |options|
        options.banner = "Usage: bake [<rules>...] [--model <model.json>] [--out <dir>] [--emit #{OPT_IN_FILES.keys.join(",")}]\n" +
                         "Defaults come from the nearest #{Project::FILE}; arguments override it."
        options.on("--model PATH", "The domain model, as JSON") { |path| @model = path }
        options.on("--out DIR", "Write emitted files here (default: #{DEFAULT_OUT})") { |dir| @out_dir = dir }
        options.on("--emit LIST", "Also emit, comma-separated: #{OPT_IN_FILES.keys.join(", ")}") do |list|
          @emit = list.split(',', remove_empty: true).to_set
        end
        options.on("--why SELECTOR", "Explain what set each value of the nodes the selector matches; writes no files") do |selector|
          @questions << {Run::WHY, selector}
        end
        options.on("--why-not SELECTOR", "List the rules that miss the nodes the selector matches, and why; writes no files") do |selector|
          @questions << {Run::WHY_NOT, selector}
        end
        options.on("-h", "--help", "Show this help") { @help = true }
        options.invalid_option { |option| raise UsageError.new("Unknown option: #{option}") }
        options.missing_option { |option| raise UsageError.new("Missing value for #{option}") }
        options.unknown_args { |before_dash, after_dash| @rules.concat(before_dash + after_dash) }
      end
    end

    private def project : Project
      begin
        @emit.try { |emit| Project.check_emit(emit, "--emit") }
      rescue error : ConfigError
        raise UsageError.new(error.message)
      end
      found = Project.find(@cwd) || Project.new(rules: [] of String, model: nil, output: nil, emit: Set(String).new)
      project = found.override(
        rules: @rules.map { |path| resolve(path) },
        model: @model.try { |path| resolve(path) },
        output: @out_dir.try { |path| resolve(path) },
        emit: @emit,
      )
      raise UsageError.new("No rules given; pass them or set 'rules' in #{Project::FILE}") if project.rules.empty?
      raise UsageError.new("No model given; pass --model or set 'model' in #{Project::FILE}") unless project.model

      project
    end

    private def bake(project : Project) : Int32
      started = Time.instant
      result = project.run(relative_to: @cwd)
      unless @questions.empty?
        @output.puts @questions.map { |flag, selector| answer(result, flag, selector) }.join("\n\n")
        return SUCCESS
      end
      files = result.files(project.emit)
      write(files, project.output || resolve(DEFAULT_OUT))
      @errors.puts summary(result.sheet_count, files.size, Time.instant - started)

      SUCCESS
    end

    private def summary(sheets : Int32, files : Int32, elapsed : Time::Span) : String
      text = "baked #{count(sheets, "sheet")} into #{count(files, "file")} in #{"%.1f" % elapsed.total_milliseconds} ms"
      return text unless files.zero?

      "#{text}; only pages are emitted by default, and none were produced (--emit adds #{OPT_IN_FILES.keys.join(", ")})"
    end

    private def count(number : Int32, noun : String) : String
      "#{number} #{noun}#{number == 1 ? "" : "s"}"
    end

    private def answer(result : Run, flag : String, selector : String) : String
      flag == Run::WHY ? result.why(selector) : result.why_not(selector)
    end

    private def write(files : Hash(String, JSON::Any), target : String) : Nil
      files.each do |name, content|
        path = File.join(target, name)
        write_file(path, content.to_pretty_json + "\n")
        @output.puts "wrote #{shown(path)}"
      end
    end

    private def write_file(path : String, text : String) : Nil
      Dir.mkdir_p(File.dirname(path))
      File.write(path, text, perm: FILE_MODE)
    rescue error : File::Error
      raise Error.new("#{shown(path)}: error: can't write the file: #{error.os_error.try(&.message) || error.message}")
    end

    private def help : Int32
      @output.puts @parser

      SUCCESS
    end

    private def usage(message : String?) : Int32
      @errors.puts message
      @errors.puts @parser

      USAGE_ERROR
    end

    private def fail(message : String?) : Int32
      @errors.puts message

      BAKE_ERROR
    end

    private def resolve(path : String) : String
      Path[path].absolute? ? path : (Path[@cwd] / path).to_s
    end

    private def shown(path : String) : String
      Path[path].relative_to(@cwd).to_posix.to_s
    end
  end
end
