module Ctt::Diagnostics
  # `code` names the error's section in errors.md; `hint` is a next step to
  # try, printed on its own line as git does.
  record Diagnostic, code : String?, file : String, line : Int32?, column : Int32?, severity : String, problem : String,
    hint : NextStep? = nil do
    ERROR   = "error"
    WARNING = "warning"
    HINT    = "hint:"

    def self.at(
      position : Position,
      severity : String,
      problem : String,
      hint : NextStep? = nil,
      code : String? = nil,
    ) : Diagnostic
      new(code, position.file, position.line, position.column, severity, problem, hint)
    end

    def self.error(at : Position | String, problem : String, hint : NextStep? = nil, code : String? = nil) : Diagnostic
      at.is_a?(Position) ? at(at, ERROR, problem, hint, code) : new(code, at, nil, nil, ERROR, problem, hint)
    end

    # "no file './base' [missing-file]"
    def message : String
      code ? "#{problem} [#{code}]" : problem
    end

    def hint_text : String?
      hint.try { |step| Output::NextStepText.render(step) }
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

    def render(paint : Output::Paint) : String
      color = severity == ERROR ? Colorize::ColorANSI::Red : Colorize::ColorANSI::Yellow
      where = paint.link(paint.style("#{location}:", bold: true), file, line, column)
      lines = ["#{where} #{paint.style("#{severity}:", color, bold: true)} #{message}"]
      lines.concat(snippet(paint, color))
      hint_text.try { |next_step| lines << "#{paint.style(HINT, :cyan)} #{next_step}" }

      lines.join('\n')
    end

    # The line it points at, a `^` under its column, as compilers show it:
    #
    #   14 |   node { name: "x" !default; }
    #      |                    ^
    private def snippet(paint : Output::Paint, color : Colorize::ColorANSI) : Array(String)
      at, column = line, self.column
      return [] of String unless at && column

      source = paint.source_line(file, at)
      return [] of String unless source

      gutter = " " * at.to_s.size
      # A tab stays a tab, so the `^` lines up however wide it shows.
      pad = source.each_char.first(column - 1).map { |char| char == '\t' ? '\t' : ' ' }.join
      pad = pad.ljust(column - 1) # a column past the line's end, as at its end of file
      # The gutter gray, the `^` the severity's colour.
      [
        "#{paint.gray("#{at} |")} #{source}".rstrip,
        "#{paint.gray("#{gutter} |")} #{pad}#{paint.style("^", color, bold: true)}",
      ]
    end
  end
end
