module Ctt::Loading
  # One JSON text a source reads, from a file or written inline: `shown` is
  # the file errors name, `origin` where inline JSON starts in its sheet, and
  # `captures` what each wildcard of a glob matched in its path.
  record JsonText, shown : String, text : String, origin : Position? = nil,
    captures : Array(String) = [] of String do
    # For inline JSON, an error's line and column count from the sheet.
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
