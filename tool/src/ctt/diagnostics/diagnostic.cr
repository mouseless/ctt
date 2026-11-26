module Ctt::Diagnostics
  record Diagnostic,
    code : String?,
    file : String,
    line : Int32?,
    column : Int32?,
    severity : String,
    problem : String,
    hint : NextStep? = nil do
    SEVERITY_ERROR   = "error"
    SEVERITY_WARNING = "warning"

    HINT = "hint:"

    def self.at(
      position : Position, severity : String, problem : String,
      hint : NextStep? = nil,
      code : String? = nil,
    ) : Diagnostic
      new(code, position.file, position.line, position.column, severity, problem, hint)
    end

    def self.error(
      at : Position | String, problem : String,
      hint : NextStep? = nil,
      code : String? = nil,
    ) : Diagnostic
      return at(at, SEVERITY_ERROR, problem, hint, code) if at.is_a?(Position)

      new(code, at, nil, nil, SEVERITY_ERROR, problem, hint)
    end

    def message : String
      code ? "#{problem} [#{code}]" : problem
    end

    def hint_text : String?
      hint.try { |step| Output::NextStepText.new(step).to_s }
    end

    def location : String
      line && column ? "#{file}:#{line}:#{column}" : file
    end

    def to_s(io : IO) : Nil
      io << location << ": " << severity << ": " << message
      hint_text.try { |text| io << '\n' << HINT << ' ' << text }
    end

    def to_json(json : JSON::Builder) : Nil
      json.object do
        json.field "code", code
        json.field "file", file
        json.field "line", line
        json.field "column", column
        json.field "severity", severity
        json.field "message", problem
        json.field "hint", hint_text
      end
    end
  end
end
