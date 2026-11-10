module Bake::Loading
  # One JSON text a source reads, from a file or written inline: `shown` is
  # the file errors name, `origin` where inline JSON starts in its sheet.
  record JsonText, shown : String, text : String, origin : Position? = nil do
    # The JSON, or an error at the line and column where it breaks, counted
    # from the sheet for inline JSON.
    def parse : JSON::Any
      JSON.parse(text)
    rescue error : JSON::ParseException
      line, column = error.line_number, error.column_number
      if start = origin
        column += start.column - 1 if line == 1
        line += start.line - 1
      end

      raise Diagnostics::InvalidJsonError.new(Position.new(shown, line, column), error.message.to_s)
    end
  end
end
