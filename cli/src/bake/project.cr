module Bake
  # The stages before Write: everything an entry sheet names, read, checked
  # and compiled, then run.
  record Prepared, program : Baking::Program, model : Domain::Model, exports : Loading::Exports, sheet_count : Int32

  class Project
    ENTRY         = "main.bake"
    STAGE_PARSE   = "parse"
    STAGE_PREPARE = "prepare"
    STAGE_RUN     = "run"

    getter entry : String
    getter libs : Array(Path)
    getter timings = {} of String => Time::Span

    def initialize(@entry : String, @libs : Array(Path) = [] of Path)
    end

    def run(relative_to : String = Dir.current, traced : Bool = false) : Baking::Result
      prepared = prepare(relative_to)

      run(prepared, traced)
    end

    def run(prepared : Prepared, traced : Bool = false) : Baking::Result
      started = Time.instant
      result = prepared.program.run(prepared.model, traced)
      @timings[STAGE_RUN] = Time.instant - started

      result
    end

    # Parse is every sheet's tokens and syntax; the rest of reading,
    # checking and compiling is Prepare. Without `with_model`, as `check`
    # does, the model isn't read.
    def prepare(relative_to : String = Dir.current, with_model : Bool = true) : Prepared
      started = Time.instant
      bundle = Loading::Bundle.load(entry, relative_to, libs)
      fail(bundle.errors)
      settings = Loading::Settings.new(bundle.settings)
      metamodel, model = Loading::Sources.new(bundle.sources, Path[relative_to].expand, libs).load(with_model)
      exports = Loading::Exports.new(bundle.exports, Path[entry].expand.parent)
      compiler = Baking::Compiler.new(bundle, metamodel, Baking::Layers.new(bundle.layers), settings.orders)
      program = compiler.compile
      @timings[STAGE_PARSE] = bundle.parse_time
      @timings[STAGE_PREPARE] = Time.instant - started - bundle.parse_time
      fail(settings.errors + exports.errors + compiler.errors)

      Prepared.new(program, model, exports, bundle.sheet_count)
    end

    # Every error prepare collected: one raises as is, more as one `Errors`.
    private def fail(errors : Array(Error)) : Nil
      raise errors.first if errors.size == 1
      raise Errors.new(errors) unless errors.empty?
    end
  end
end
