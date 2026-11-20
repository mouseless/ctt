module Ctt::Output
  # A diagnostic as the command line prints it, gcc's form, then the line it
  # points at and its next step.
  module DiagnosticText
    def self.render(diagnostic : Diagnostics::Diagnostic, paint : Paint) : String
      error = diagnostic.severity == Diagnostics::Diagnostic::ERROR
      color = error ? Colorize::ColorANSI::Red : Colorize::ColorANSI::Yellow
      location = paint.style("#{diagnostic.location}:", bold: true)
      where = paint.link(location, diagnostic.file, diagnostic.line, diagnostic.column)
      lines = ["#{where} #{paint.style("#{diagnostic.severity}:", color, bold: true)} #{diagnostic.message}"]
      lines.concat(snippet(diagnostic, paint))
      hint = paint.style(Diagnostics::Diagnostic::HINT, :cyan)
      diagnostic.hint_text.try { |next_step| lines << "#{hint} #{next_step}" }

      lines.join('\n')
    end

    # The line it points at, a `^` under its column, as rustc shows it:
    #
    #   14 |   node { name: "x" !default; }
    #      |                    ^
    private def self.snippet(diagnostic : Diagnostics::Diagnostic, paint : Paint) : Array(String)
      at, column = diagnostic.line, diagnostic.column
      return [] of String unless at && column

      source = paint.source_line(diagnostic.file, at) || return [] of String
      gutter = " " * at.to_s.size
      # A tab stays a tab, so the `^` lines up however wide it shows.
      pad = source.each_char.first(column - 1).map { |char| char == '\t' ? '\t' : ' ' }.join
      pad = pad.ljust(column - 1) # a column past the line's end, as at its end of file
      [
        "#{paint.gray("#{at} |")} #{source}".rstrip,
        "#{paint.gray("#{gutter} |")} #{pad}#{paint.style("^", bold: true)}",
      ]
    end
  end
end
