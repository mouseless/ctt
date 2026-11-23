module Ctt::Diagnostics
  record AddSearchPath
  alias NextStep = Output::Question | AddSearchPath
end
