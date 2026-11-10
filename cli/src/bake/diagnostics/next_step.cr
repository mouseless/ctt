module Bake::Diagnostics
  # What to try after a diagnostic, as data; `Output::NextStepText` words it
  # for the command line, so the language never names a command or option.
  #
  # Ask inspect about a selector in a target block, by ref ID when `id`,
  # with misses when `misses`.
  record AskInspect, target : String, selector : String, property : String? = nil, id : Bool = false,
    misses : Bool = false
  # A bare path found nothing in the search paths.
  record AddSearchPath
  alias NextStep = AskInspect | AddSearchPath
end
