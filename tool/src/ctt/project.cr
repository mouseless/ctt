module Ctt
  record Prepared,
    program : Transforming::Program,
    tree : Trees::Tree,
    exports : Array(Exports::ExportEntry),
    sheet_count : Int32

  class Project
    ENTRY = "main.ctts"

    STAGE_PARSE   = "parse"
    STAGE_PREPARE = "prepare"
    STAGE_RUN     = "run"

    getter entry : String
    getter libs : Array(Path)
    getter timings = {} of String => Time::Span

    def initialize(@entry : String, @libs : Array(Path) = [] of Path)
    end

    def self.entry_in(folder : String) : String
      File.join(folder, ENTRY)
    end

    def run(relative_to : String = Dir.current, traced : Bool = false) : Transforming::Result
      prepared = prepare(relative_to)

      run(prepared, traced)
    end

    def run(prepared : Prepared, traced : Bool = false) : Transforming::Result
      started = Time.instant
      result = prepared.program.run(prepared.tree, traced)
      @timings[STAGE_RUN] = Time.instant - started
      traced ? result.checks.check_rules : result.checks.check

      result
    end

    private def configured(bundle : Sheets::Bundle) : Hash(String, Syntax::CustomAttribute)
      bundle.customs.to_h { |custom| {custom.name, custom} }
    end

    def prepare(relative_to : String = Dir.current, with_tree : Bool = true) : Prepared
      started = Time.instant
      bundle = Sheets::Bundle.load(entry, relative_to, libs)
      Errors.fail(bundle.errors, bundle.warnings)
      settings = Config::Settings.new(bundle.settings, Path[entry].expand.parent)
      sources = Imports::Sources.new(bundle.sources, Path[relative_to].expand, libs, settings.source_id)
      schema, tree = sources.load(with_tree)
      exports = Exports::ExportEntry.all(bundle.exports, settings.out_dir)
      compiler = Transforming::Compiler.new(bundle, schema, Layers::Matrix.new(bundle.layers), configured(bundle))
      program = compiler.compile
      @timings[STAGE_PARSE] = bundle.parse_time
      @timings[STAGE_PREPARE] = Time.instant - started - bundle.parse_time
      Errors.fail(settings.errors + compiler.errors, program.warnings)

      Prepared.new(program, tree, exports, bundle.sheet_count)
    end
  end
end
