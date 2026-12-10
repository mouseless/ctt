require "./tree_text"

module Ctt::Imports
  struct JsonText < TreeText
    getter text : String

    def initialize(
      shown : String, @text : String,
      origin : Position? = nil,
      captures : Array(String) = [] of String,
    )
      super(shown, origin, captures)
    end

    def read : Trees::Value
      parse.to_value
    end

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
      if found = Parsing::NumberRangeError::IN_JSON.match(message)
        raise Parsing::NumberRangeError.new(at, found[1])
      end

      raise Diagnostics::InvalidJsonError.new(at, message)
    end
  end
end
