module Ctt::Diagnostics
  record Diagnostic,
    code : String?,
    file : String,
    line : Int32?,
    column : Int32?,
    severity : String,
    problem : String,
    hint : NextStep? = nil,
    rank : Int32 = 0,
    more : Int32 = 0 do
    SEVERITY_ERROR   = "error"
    SEVERITY_WARNING = "warning"

    def self.at(
      position : Position, severity : String, problem : String,
      hint : NextStep? = nil,
      code : String? = nil,
    ) : Diagnostic
      new(code, position.file, position.line, position.column, severity, problem, hint)
    end

    def message : String
      code ? "#{problem} [#{code}]" : problem
    end

    def location : String
      line && column ? "#{file}:#{line}:#{column}" : file
    end

    def to_s(io : IO) : Nil
      io << location << ": " << severity << ": " << message
    end
  end
end
