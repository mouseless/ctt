module Ctt::Diagnostics
  struct Diagnostic
    def self.error(
      at : Position | String, problem : String,
      hint : NextStep? = nil,
      code : String? = nil,
    ) : Diagnostic
      return new(code, at, nil, nil, SEVERITY_ERROR, problem, hint) if at.is_a?(String)

      found = at.located
      return new(code, found.file, nil, nil, SEVERITY_ERROR, problem, hint) if found.line.zero?

      at(found, SEVERITY_ERROR, problem, hint, code)
    end
  end
end
