module Bake::Output
  # A diagnostic's next step as the command line words it, after `hint:`.
  module NextStepText
    def self.render(step : Diagnostics::NextStep) : String
      case step
      in Diagnostics::AskInspect    then inspect(step)
      in Diagnostics::AddSearchPath then "add a search path with --lib or BAKE_LIB"
      end
    end

    # The target is quoted for the shell: a selector's `#`, a full id's `\`.
    private def self.inspect(step : Diagnostics::AskInspect) : String
      parts = ["bake inspect", "'#{step.target}'"]
      step.name.try { |name| parts << name }
      parts << "--id" if step.id
      parts << "--#{step.question}"

      parts.join(' ')
    end
  end
end
