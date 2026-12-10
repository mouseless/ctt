module Ctt::Diagnostics
  struct Diagnostic
    def self.error(
      at : Position | String, problem : String,
      hint : NextStep? = nil,
      code : String? = nil,
    ) : Diagnostic
      return new(code, at, nil, nil, SEVERITY_ERROR, problem, hint) if at.is_a?(String)
      return new(code, at.file, nil, nil, SEVERITY_ERROR, problem, hint) if at.line.zero?

      at(at, SEVERITY_ERROR, problem, hint, code)
    end
  end
end
