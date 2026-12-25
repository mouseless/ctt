module Ctt::Imports
  class JsonParser
    NESTING_MOST = 512

    @at : Pointer(UInt8)
    @keys = StringPool.new
    @nesting = 0

    def initialize(@text : String)
      @at = @text.to_unsafe
    end

    def read : Trees::Value
      held = value
      refuse unless blank == '\0' && @at - @text.to_unsafe == @text.bytesize

      held
    rescue JSON::ParseException
      JSON.parse(@text)

      raise "BUG: JSON refused that the stock parser takes"
    end

    private def refuse : NoReturn
      raise JSON::ParseException.new("refused", 0, 0)
    end

    private def char : Char
      @at.value.unsafe_chr
    end

    private def blank : Char
      while char.in?(' ', '\n', '\t', '\r')
        @at += 1
      end

      char
    end

    private def value : Trees::Value
      case blank
      when '"'           then Trees::Value.new(quoted { |start, size| String.new(start, size) })
      when '{'           then Trees::Value.new(nested { object })
      when '['           then Trees::Value.new(nested { list })
      when 't'           then word("true", true)
      when 'f'           then word("false", false)
      when 'n'           then word("null", Trees::None.new)
      when '-', '0'..'9' then Trees::Value.new(number)
      else                    refuse
      end
    end

    private def nested(& : -> T) : T forall T
      @nesting += 1
      refuse if @nesting > NESTING_MOST

      @at += 1
      held = yield
      @at += 1
      @nesting -= 1

      held
    end

    private def word(written : String, meant : Trees::Value::Type) : Trees::Value
      written.each_byte do |byte|
        refuse unless @at.value == byte

        @at += 1
      end

      Trees::Value.new(meant)
    end

    private def list : Array(Trees::Value)
      held = [] of Trees::Value
      return held if blank == ']'

      while true
        held << value
        return held unless more?(']')
      end
    end

    private def object : Hash(String, Trees::Value)
      held = {} of String => Trees::Value
      return held if blank == '}'

      while true
        refuse unless blank == '"'

        key = quoted { |start, size| @keys.get(start, size) }
        refuse unless blank == ':'

        @at += 1
        held[key] = value
        return held unless more?('}')
      end
    end

    private def more?(closing : Char) : Bool
      return false if blank == closing

      refuse unless char == ','

      @at += 1

      true
    end

    private def quoted(& : Pointer(UInt8), Int32 -> String) : String
      start = @at + 1
      escaped = false
      while true
        @at += 1
        case char
        when '"'            then break
        when '\0'..'\u001f' then refuse
        when '\\'
          escaped = true
          @at += 1
          refuse if char == '\0'
        end
      end
      size = (@at - start).to_i
      @at += 1

      escaped ? JSON.parse(String.new(start - 1, size + 2)).as_s : yield(start, size)
    end

    private def number : Int64 | Float64
      start = @at
      @at += 1 if char == '-'
      leading = char
      whole = digits
      refuse if leading == '0' && whole > 1

      float = false
      if char == '.'
        float = true
        @at += 1
        digits
      end
      if char.in?('e', 'E')
        float = true
        @at += 1
        @at += 1 if char.in?('+', '-')
        digits
      end
      written = String.new(start, @at - start)

      (float ? written.to_f64? : written.to_i64?) || refuse
    end

    private def digits : Int32
      count = 0
      while char.in?('0'..'9')
        count += 1
        @at += 1
      end
      refuse if count == 0

      count
    end
  end
end
