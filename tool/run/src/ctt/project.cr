module Ctt
  class Project
    STAGE_RUN = "run"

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
  end
end
