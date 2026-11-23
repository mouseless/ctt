module Ctt::Output
  # A diagnostic's next step as the command line words it, after `hint:`.
  module NextStepText
    def self.render(step : Diagnostics::NextStep) : String
      case step
      in Question                   then inspect(step)
      in Diagnostics::AddSearchPath then "add a search path with --lib or CTT_LIB"
      end
    end

    # The selector is quoted for the shell: a selector's `#`, a ref ID's `\`.
    private def self.inspect(step : Question) : String
      parts = ["cttt inspect", step.target, step.location ? step.selector : "'#{step.selector}'"]
      parts << "--id" if step.id
      parts << "--misses" if step.misses

      parts.join(' ')
    end
  end
end
