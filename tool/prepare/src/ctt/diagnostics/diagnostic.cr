module Ctt::Diagnostics
  struct Diagnostic
    def self.error(
      at : Position | String, problem : String,
      hint : NextStep? = nil,
      code : String? = nil,
    ) : Diagnostic
      return at(at, SEVERITY_ERROR, problem, hint, code) if at.is_a?(Position)

      new(code, at, nil, nil, SEVERITY_ERROR, problem, hint)
    end
  end
end
