module Ctt::Output
  struct NextStepText
    def initialize(@step : Diagnostics::NextStep)
    end

    def to_s(io : IO) : Nil
      case step = @step
      in Question                   then io << command(step)
      in Diagnostics::AddSearchPath then io << "add a search path with --lib or CTT_LIB"
      end
    end

    private def command(question : Question) : String
      parts = ["cttt inspect", question.rule_kind, question.location ? question.selector : "'#{question.selector}'"]
      parts << "--id" if question.id
      parts << "--misses" if question.misses

      parts.join(' ')
    end
  end
end
