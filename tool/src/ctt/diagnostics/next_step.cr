module Ctt::Diagnostics
  # What to try after a diagnostic, as data; `Output::NextStepText` words it
  # for the command line, so the language never names a command or option.
  #
  # A question to ask inspect, or, after a bare path found nothing in the
  # search paths, adding one.
  record AddSearchPath
  alias NextStep = Output::Question | AddSearchPath
end
