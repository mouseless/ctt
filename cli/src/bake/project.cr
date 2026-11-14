module Bake
  # The stages before Write: everything an entry sheet names, read, checked
  # and compiled, then run.
  record Prepared, program : Baking::Program, tree : Domain::Tree, exports : Loading::Exports, sheet_count : Int32

  class Project
    ENTRY = "main.bake"
    # TEMP: `main.bake` until every sheet has moved to `.ctts`.
    ENTRIES       = {ENTRY, "main.ctts"}
    STAGE_PARSE   = "parse"
    STAGE_PREPARE = "prepare"
    STAGE_RUN     = "run"

    getter entry : String
    getter libs : Array(Path)
    getter timings = {} of String => Time::Span

    def initialize(@entry : String, @libs : Array(Path) = [] of Path)
    end

    # The folder's entry sheet, `main.bake` when it has none.
    def self.entry_in(folder : String) : String
      ENTRIES.map { |name| File.join(folder, name) }.find { |path| File.file?(path) } || File.join(folder, ENTRY)
    end

    def run(relative_to : String = Dir.current, traced : Bool = false) : Baking::Result
      prepared = prepare(relative_to)

      run(prepared, traced)
    end

    def run(prepared : Prepared, traced : Bool = false) : Baking::Result
      started = Time.instant
      result = prepared.program.run(prepared.tree, traced)
      @timings[STAGE_RUN] = Time.instant - started
      # Inspect answers a run failing only at its end, to show why.
      traced ? result.checks.check_rules : result.checks.check

      result
    end

    # Parse is every sheet's tokens and syntax; the rest of reading,
    # checking and compiling is Prepare. Without `with_tree`, as `check`
    # does, the tree isn't read.
    def prepare(relative_to : String = Dir.current, with_tree : Bool = true) : Prepared
      started = Time.instant
      bundle = Loading::Bundle.load(entry, relative_to, libs)
      Errors.fail(bundle.errors)
      settings = Loading::Settings.new(bundle.settings, Path[entry].expand.parent)
      sources = Loading::Sources.new(bundle.sources, Path[relative_to].expand, libs, settings.source_id)
      schema, tree = sources.load(with_tree)
      exports = Loading::Exports.new(bundle.exports, settings.out_dir)
      compiler = Baking::Compiler.new(bundle, schema, Baking::Layers.new(bundle.layers))
      program = compiler.compile
      @timings[STAGE_PARSE] = bundle.parse_time
      @timings[STAGE_PREPARE] = Time.instant - started - bundle.parse_time
      Errors.fail(settings.errors + compiler.errors)

      Prepared.new(program, tree, exports, bundle.sheet_count)
    end
  end
end
