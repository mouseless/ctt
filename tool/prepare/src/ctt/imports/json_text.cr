module Ctt::Imports
  record JsonText, shown : String, text : String, origin : Position? = nil, captures : Array(String) = [] of String do
    NUMBER_OUT_OF_RANGE = /\AInvalid (?:Int64|Float64): "([^"]+)"/

    def parse : JSON::Any
      JSON.parse(text)
    rescue error : JSON::ParseException
      line, column = error.line_number, error.column_number
      if start = origin
        column += start.column - 1 if line == 1
        line += start.line - 1
      end

      at = Position.new(shown, line, column)
      message = error.message.to_s
      NUMBER_OUT_OF_RANGE.match(message).try { |found| raise Parsing::NumberRangeError.new(at, found[1]) }

      raise Diagnostics::InvalidJsonError.new(at, message)
    end
  end
end
