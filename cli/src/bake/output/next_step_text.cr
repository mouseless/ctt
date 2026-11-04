module Bake::Output
  # A diagnostic's next step as the command line words it, after `hint:`.
  module NextStepText
    def self.render(step : Diagnostics::NextStep) : String
      case step
      in Diagnostics::AskInspect    then inspect(step)
      in Diagnostics::AddSearchPath then "add a search path with --lib or BAKE_LIB"
      end
    end

    # The selector is quoted for the shell: a selector's `#`, a full id's `\`.
    private def self.inspect(step : Diagnostics::AskInspect) : String
      parts = ["bake inspect", step.target, "'#{step.selector}'"]
      step.property.try { |property| parts << property }
      parts << "--id" if step.id
      parts << "--misses" if step.misses

      parts.join(' ')
    end
  end
end
