module Bake::Diagnostics
  # What to try after a diagnostic, as data; `Output::NextStepText` words it
  # for the command line, so the language never names a command or option.
  #
  # Ask inspect a question about a target, by full id when `id`.
  record AskInspect, target : String, name : String?, question : String, id : Bool = false
  # A bare path found nothing in the search paths.
  record AddSearchPath
  alias NextStep = AskInspect | AddSearchPath
end
