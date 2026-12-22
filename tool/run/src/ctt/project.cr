module Ctt
  class Project
    STAGE_RUN = "run"

    def run(
      relative_to : String = Dir.current,
      traced : Bool = false,
      max_depth : Int32 = Transforming::Program::DEFAULT_MAX_DEPTH,
    ) : Transforming::Result
      prepared = prepare(relative_to)

      run(prepared, traced, max_depth)
    end

    def run(
      prepared : Prepared,
      traced : Bool = false,
      max_depth : Int32 = Transforming::Program::DEFAULT_MAX_DEPTH,
    ) : Transforming::Result
      started = Time.instant
      result = prepared.program.run(prepared, traced, max_depth, prepared.exports)
      @timings[STAGE_RUN] = Time.instant - started
      traced ? result.checks.check_rules : result.checks.check

      result
    end
  end
end
