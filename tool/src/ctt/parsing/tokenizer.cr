module Ctt::Parsing
  class Tokenizer
    COMMENT_OPEN  = "/*"
    COMMENT_CLOSE = "*/"
    COMMENT_LINE  = "//"

    CHAR_QUOTE    = '"'
    CHAR_BACKTICK = '`'
    CHAR_ESCAPE   = '\\'
    CHAR_AT       = '@'
    CHAR_DASH     = '-'

    ORDER_MARK = '!'
    ORDER_ENDS = {'{', '}', ';', '!', '\n'}

    JSON_OPEN    = '{'
    JSON_CLOSE   = '}'
    JSON_ESCAPES = {'n' => '\n', 't' => '\t', 'r' => '\r', 'b' => '\b', 'f' => '\f'}

    NAME_MARKERS = {"#", ".", "::"}

    getter ended : Diagnostics::SheetError? = nil

    def initialize(source : String, @file : String)
      @chars = source.chars
      @index = 0
      @line = 1
      @column = 1
      @spaced = false
      @comment = nil.as(String?)
      @line_comment = false
    end

    def tokens : Array(Token)
      result = [] of Token
      read(result)

      result
    end

    private def read(result : Array(Token)) : Nil
      loop do
        skip_space
        token = read_token
        result << token
        return if token.kind.end_of_file?
      end
    rescue error : Diagnostics::SheetError
      @ended = error
      result << Token.new(TokenKind::EndOfFile, "", error.position, true, nil)
    end

    private def skip_space : Nil
      @spaced = false
      @comment = nil
      @line_comment = false
      own_line = @index == 0
      loop do
        char = peek
        if char && char.whitespace?
          own_line ||= char == '\n'
          advance
          @spaced = true
        elsif at?(COMMENT_OPEN)
          read_comment
          @spaced = true
        elsif at?(COMMENT_LINE)
          read_line_comment
          @spaced = true
        else
          return
        end

        @comment = nil unless own_line
      end
    end

    private def read_comment : Nil
      start = position
      COMMENT_OPEN.size.times { advance }
      text = String.build do |io|
        until at?(COMMENT_CLOSE)
          char = peek || raise UnclosedCommentError.new(start)
          io << char
          advance
        end
      end

      COMMENT_CLOSE.size.times { advance }
      @comment = text.strip
      @line_comment = false
    end

    private def read_line_comment : Nil
      COMMENT_LINE.size.times { advance }
      text = String.build do |io|
        while (char = peek) && char != '\n'
          io << char
          advance
        end
      end

      previous = @comment if @line_comment
      @comment = previous ? "#{previous} #{text.strip}" : text.strip
      @line_comment = true
    end

    private def read_token : Token
      start = position
      char = peek
      return token(TokenKind::EndOfFile, "", start) unless char
      return token(TokenKind::Name, read_name, start) if char.ascii_lowercase? || char == CHAR_ESCAPE
      return token(TokenKind::AtKeyword, read_at_keyword, start) if char == CHAR_AT && peek(1).try(&.ascii_lowercase?)
      return token(TokenKind::Text, read_text(start, CHAR_QUOTE), start) if char == CHAR_QUOTE
      return token(TokenKind::Name, read_text(start, CHAR_BACKTICK), start, exact: true) if char == CHAR_BACKTICK
      return token(TokenKind::CustomAttribute, read_custom_attribute, start) if custom_attribute_start?
      return token(TokenKind::Number, read_number, start) if number_start?
      return token(TokenKind::Order, read_order, start) if char == ORDER_MARK
      return token(TokenKind::Json, read_json(start), start) if json_start?

      symbol = longest_symbol || raise UnexpectedCharacterError.new(start, char)
      symbol.size.times { advance }
      if NAME_MARKERS.includes?(symbol) && (digit = peek) && digit.ascii_number?
        raise UnexpectedCharacterError.new(position, digit)
      end

      token(Punctuation::TABLE[symbol], symbol, start)
    end

    private def read_at_keyword : String
      advance

      "#{CHAR_AT}#{read_name}"
    end

    private def number_start? : Bool
      char = peek || return false

      char.ascii_number? || (char == CHAR_DASH && !!peek(1).try(&.ascii_number?))
    end

    private def custom_attribute_start? : Bool
      peek == CHAR_DASH && peek(1) == CHAR_DASH && !!peek(2).try { |char| char.ascii_lowercase? || char == CHAR_ESCAPE }
    end

    private def read_custom_attribute : String
      2.times { advance }

      "#{CHAR_DASH}#{CHAR_DASH}#{read_name}"
    end

    private def read_name : String
      String.build do |io|
        read_segment(io)
        while peek == CHAR_DASH
          dashes = peek(1) == CHAR_DASH ? 2 : 1
          word_start = peek(dashes) || break
          break unless word_start.ascii_lowercase? || word_start.ascii_number? || word_start == CHAR_ESCAPE

          dashes.times { io << CHAR_DASH; advance }
          raise UnexpectedCharacterError.new(position, word_start) if word_start.ascii_number?

          read_segment(io)
        end
      end
    end

    private def read_segment(io : IO) : Nil
      while (char = peek)
        if char == CHAR_ESCAPE && (escaped = peek(1))
          advance
          char = escaped
        elsif !(char.ascii_lowercase? || char.ascii_number?)
          break
        end

        io << char
        advance
      end
    end

    private def read_order : String
      advance
      String.build do |io|
        while (char = peek) && !ORDER_ENDS.includes?(char) && !at?(COMMENT_LINE)
          io << char
          advance
        end
      end
    end

    private def read_number : String
      String.build do |io|
        if peek == CHAR_DASH
          io << CHAR_DASH
          advance
        end

        read_digits(io)
        if peek == '.' && peek(1).try(&.ascii_number?)
          io << '.'
          advance
          read_digits(io)
        end
      end
    end

    private def read_digits(io : IO) : Nil
      while (char = peek) && char.ascii_number?
        io << char
        advance
      end
    end

    private def json_start? : Bool
      return false unless peek == JSON_OPEN

      offset = 1
      while peek(offset).try(&.whitespace?)
        offset += 1
      end

      peek(offset) == CHAR_QUOTE
    end

    private def read_json(start : Position) : String
      depth = 0
      String.build do |io|
        loop do
          char = peek || raise UnclosedError.new(start, "{")
          if char == CHAR_QUOTE
            io << read_quoted
            next
          end

          io << char
          advance
          depth += 1 if char == JSON_OPEN
          depth -= 1 if char == JSON_CLOSE
          break if depth.zero?
        end
      end
    end

    private def read_quoted : String
      String.build do |io|
        io << CHAR_QUOTE
        advance
        until peek == CHAR_QUOTE
          char = peek || return io.to_s
          io << char
          advance
          if char == CHAR_ESCAPE && (escaped = peek)
            io << escaped
            advance
          end
        end

        io << CHAR_QUOTE
        advance
      end
    end

    private def read_text(start : Position, closing : Char) : String
      advance
      text = String.build do |io|
        until peek == closing
          char = peek
          raise UnclosedStringError.new(start) if char.nil? || char == '\n'

          advance
          if char == CHAR_ESCAPE
            escaped = peek || raise UnclosedStringError.new(start)
            advance
            closing == CHAR_QUOTE ? json_escape(io, escaped) : io << escaped
          else
            io << char
          end
        end
      end

      advance

      text
    end

    private def json_escape(io : IO, escaped : Char) : Nil
      return io << JSON_ESCAPES[escaped] if JSON_ESCAPES.has_key?(escaped)
      return io << escaped unless escaped == 'u'

      code = unicode_digits
      if 0xD800 <= code <= 0xDBFF && peek == CHAR_ESCAPE && peek(1) == 'u'
        advance
        advance
        code = 0x10000 + ((code - 0xD800) << 10) + (unicode_digits - 0xDC00)
      end
      io << code.chr
    end

    private def unicode_digits : Int32
      digits = String.build { |io| 4.times { io << (peek || break); advance } }

      digits.to_i?(16) || 0xFFFD
    end

    private def token(
      kind : TokenKind, text : String, start : Position,
      exact : Bool = false,
    ) : Token
      Token.new(kind, text, start, @spaced, @comment, exact)
    end

    private def at?(text : String) : Bool
      text.each_char.with_index.all? { |char, offset| peek(offset) == char }
    end

    private def peek(
      offset : Int32 = 0,
    ) : Char?
      @chars[@index + offset]?
    end

    private def advance : Nil
      if @chars[@index] == '\n'
        @line += 1
        @column = 1
      else
        @column += 1
      end

      @index += 1
    end

    private def position : Position
      Position.new(@file, @line, @column)
    end

    private def longest_symbol : String?
      Punctuation::LONGEST_FIRST.find do |text|
        text.each_char.with_index.all? { |char, offset| @chars[@index + offset]? == char }
      end
    end
  end
end
