module Ctt::Output
  struct NextStepText
    COMMAND = "cttt"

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

    private def text(next_step : Diagnostics::SearchHelp) : String
      "#{COMMAND} help --search #{next_step.words}"
    end

    private def text(next_step : Diagnostics::RaiseMaxDepth) : String
      ([COMMAND, next_step.entry, "--max-depth", next_step.depth.to_s].compact + libs(next_step.libs)).join(' ')
    end

    private def command(question : Diagnostics::Question) : String
      parts = [COMMAND, question.entry, "inspect", question.rule_kind].compact
      parts << (question.location ? question.selector : "'#{question.selector}'")
      parts << "--id" if question.id
      parts << "--misses" if question.misses

      (parts + libs(question.libs)).join(' ')
    end

    private def libs(dirs : Array(String)) : Array(String)
      dirs.flat_map { |dir| ["--lib", dir] }
    end
  end
end
