module Ctt::Output
  struct NextStepText
    def initialize(@next_step : Diagnostics::NextStep)
    end

    def to_s(io : IO) : Nil
      io << text(@next_step)
    end

    private def text(next_step : Diagnostics::Question) : String
      command(next_step)
    end

    private def text(next_step : Diagnostics::AddSearchPath) : String
      "add a search path with --lib or CTT_LIB"
    end

    private def text(next_step : Diagnostics::RaiseMaxDepth) : String
      "cttt --max-depth #{next_step.depth}"
    end

    private def command(question : Diagnostics::Question) : String
      parts = ["cttt inspect", question.rule_kind, question.location ? question.selector : "'#{question.selector}'"]
      parts << "--id" if question.id
      parts << "--misses" if question.misses

      parts.join(' ')
    end
  end
end
