module Ctt::Output
  struct DiagnosticText
    NODE = "node"

    LINE_CUT   = "..."
    LINE_WIDTH = 120

    def initialize(@diagnostic : Diagnostics::Diagnostic, @paint : Paint)
    end

    def to_s(io : IO) : Nil
      error = @diagnostic.severity == Diagnostics::Diagnostic::SEVERITY_ERROR
      color = error ? Colorize::ColorANSI::Red : Colorize::ColorANSI::Yellow
      location = @paint.style("#{@diagnostic.location}:", bold: true)
      where = @paint.link(location, @diagnostic.file, @diagnostic.line, @diagnostic.column)
      lines = ["#{where} #{@paint.style("#{@diagnostic.severity}:", color, bold: true)} #{@diagnostic.message}"]
      lines.concat(snippet)
      hint = @paint.style(Diagnostics::Diagnostic::HINT, :cyan)
      @diagnostic.hint_text.try { |next_step| lines << "#{AnswerText::LAYOUT_INDENT}#{hint} #{next_step}" }
      more.try { |counted| lines << "#{AnswerText::LAYOUT_INDENT}#{@paint.gray(counted)}" }

      io << lines.join('\n')
    end

    private def more : String?
      count = @diagnostic.more
      return if count <= 0

      "(and #{count} more #{count == 1 ? NODE : NODE.wording.plural}, same error)"
    end

    private def snippet : Array(String)
      at, column = @diagnostic.line, @diagnostic.column
      return [] of String unless at && column

      source = @paint.source_line(@diagnostic.file, at) || return [] of String
      source, place = cut(source, column - 1)
      gutter = " " * at.to_s.size
      pad = source.each_char.first(place).map { |char| char == '\t' ? '\t' : ' ' }.join
      pad = pad.ljust(place)
      [
        "#{@paint.gray("#{at} |")} #{source}".rstrip,
        "#{@paint.gray("#{gutter} |")} #{pad}#{@paint.style("^", bold: true)}",
      ]
    end

    private def cut(line : String, place : Int32) : {String, Int32}
      left_out = line.size - LINE_WIDTH
      return {line, place} unless left_out > 0

      from = (place - LINE_WIDTH // 2).clamp(0, left_out)
      before = from > 0 ? LINE_CUT : ""
      after = from < left_out ? LINE_CUT : ""

      {"#{before}#{line[from, LINE_WIDTH]}#{after}", before.size + place - from}
    end
  end
end
