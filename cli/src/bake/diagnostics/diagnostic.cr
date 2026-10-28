module Bake::Diagnostics
  record Diagnostic, file : String, line : Int32?, column : Int32?, severity : String, problem : String do
    ERROR   = "error"
    WARNING = "warning"

    def self.at(position : Position, severity : String, problem : String) : Diagnostic
      new(position.file, position.line, position.column, severity, problem)
    end

    def location : String
      line && column ? "#{file}:#{line}:#{column}" : file
    end

    def to_s(io : IO) : Nil
      io << location << ": " << severity << ": " << problem
    end

    def render(paint : Output::Paint) : String
      color = severity == ERROR ? Colorize::ColorANSI::Red : Colorize::ColorANSI::Yellow
      where = paint.link(paint.style("#{location}:", bold: true), file, line, column)

      "#{where} #{paint.style("#{severity}:", color, bold: true)} #{problem}"
    end
  end
end
