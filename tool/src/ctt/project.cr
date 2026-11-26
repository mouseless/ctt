module Ctt
  class Project
    ENTRY = "main.ctts"

    STAGE_PARSE   = "parse"
    STAGE_PREPARE = "prepare"
    STAGE_RUN     = "run"

    def self.entry_in(folder : String) : String
      File.join(folder, ENTRY)
    end

    getter entry : String
    getter libs : Array(Path)
    getter timings = {} of String => Time::Span

    def initialize(
      @entry : String,
      @libs : Array(Path) = [] of Path,
    )
    end

    def run(
      relative_to : String = Dir.current,
      traced : Bool = false,
    ) : Transforming::Result
      prepared = prepare(relative_to)

      run(prepared, traced)
    end

    def run(
      prepared : Prepared,
      traced : Bool = false,
    ) : Transforming::Result
      started = Time.instant
      result = prepared.program.run(prepared, traced)
      @timings[STAGE_RUN] = Time.instant - started
      traced ? result.checks.check_rules : result.checks.check

      result
    end

    def prepare(
      relative_to : String = Dir.current,
      with_tree : Bool = true,
    ) : Prepared
      Prepare.new(self, relative_to, with_tree).execute
    end
  end
end
