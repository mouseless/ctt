module Bake::Diagnostics
  # `hint` is a next step to try, printed on its own line as git does.
  record Diagnostic, file : String, line : Int32?, column : Int32?, severity : String, problem : String, hint : NextStep? = nil do
    ERROR   = "error"
    WARNING = "warning"
    HINT    = "hint:"

    def self.at(position : Position, severity : String, problem : String, hint : NextStep? = nil) : Diagnostic
      new(position.file, position.line, position.column, severity, problem, hint)
    end

    # An error at a sheet position, or at a file when there is none.
    def self.error(at : Position | String, problem : String, hint : NextStep? = nil) : Diagnostic
      at.is_a?(Position) ? at(at, ERROR, problem, hint) : new(at, nil, nil, ERROR, problem, hint)
    end

    def hint_text : String?
      hint.try { |step| Output::NextStepText.render(step) }
    end

    def location : String
      line && column ? "#{file}:#{line}:#{column}" : file
    end

    def to_s(io : IO) : Nil
      io << location << ": " << severity << ": " << problem
      hint_text.try { |text| io << '\n' << HINT << ' ' << text }
    end

    def to_json(json : JSON::Builder) : Nil
      json.object do
        json.field "file", file
        json.field "line", line
        json.field "column", column
        json.field "severity", severity
        json.field "message", problem
        json.field "hint", hint_text
      end
    end

    def render(paint : Output::Paint) : String
      color = severity == ERROR ? Colorize::ColorANSI::Red : Colorize::ColorANSI::Yellow
      where = paint.link(paint.style("#{location}:", bold: true), file, line, column)
      text = "#{where} #{paint.style("#{severity}:", color, bold: true)} #{problem}"
      hint_text.try { |next_step| return "#{text}\n#{paint.style(HINT, :cyan)} #{next_step}" }

      text
    end
  end
end
