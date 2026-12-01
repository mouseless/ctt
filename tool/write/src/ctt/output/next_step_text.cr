module Ctt::Output
  struct NextStepText
    def initialize(@step : Diagnostics::NextStep)
    end

    def to_s(io : IO) : Nil
      io << text(@step)
    end

    private def text(step : Diagnostics::Question) : String
      command(step)
    end

    private def text(step : Diagnostics::AddSearchPath) : String
      "add a search path with --lib or CTT_LIB"
    end

    private def text(step : Diagnostics::RaiseMaxDepth) : String
      "cttt --max-depth #{step.depth}"
    end

    private def command(question : Diagnostics::Question) : String
      parts = ["cttt inspect", question.rule_kind, question.location ? question.selector : "'#{question.selector}'"]
      parts << "--id" if question.id
      parts << "--misses" if question.misses

      parts.join(' ')
    end
  end
end
