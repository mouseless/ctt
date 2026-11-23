module Ctt::Loading
  record JsonText, shown : String, text : String, origin : Position? = nil,
    captures : Array(String) = [] of String do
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
