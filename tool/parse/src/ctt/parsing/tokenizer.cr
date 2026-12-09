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
    ORDER_ENDS = {'{', '}', ';', '!', ',', '\n'}

    JSON_OPEN    = '{'
    JSON_CLOSE   = '}'
    JSON_ESCAPES = {'n' => '\n', 't' => '\t', 'r' => '\r', 'b' => '\b', 'f' => '\f'}
    JSON_QUOTED  = {'"', '\\', '/'}

    NAME_MARKERS = {"#", ".", "::"}

    TOKEN_SIZE = 4

    getter ended : Diagnostics::SheetError? = nil
    getter escape_errors = [] of Diagnostics::SheetError

    def initialize(source : String, @file : String)
      @chars = source.chars
      @index = 0
      @line = 1
      @column = 1
      @spaced = false
      @comment = nil.as(String?)
    end

    def tokens : Array(Token)
      result = Array(Token).new(@chars.size // TOKEN_SIZE)
      read(result)

      result
    end

    private def read(result : Array(Token)) : Nil
      loop do
        skip_space
        token = read_token
        result << token
        return if token.kind.end_of_file?

        read_json_value(result) if json_value_ahead?(token)
      end
    rescue error : Diagnostics::SheetError
      @ended = error
      result << Token.new(TokenKind::EndOfFile, "", error.position, true, nil)
    end

    private def skip_space : Nil
      @spaced = false
      @comment = nil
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
      @comment = text.split.join(' ')
    end

    private def read_line_comment : Nil
      COMMENT_LINE.size.times { advance }
      text = String.build do |io|
        while (char = peek) && char != '\n'
          io << char
          advance
        end
      end

      @comment = text.strip
    end

    private def read_token : Token
      start = position
      char = peek
      return token(TokenKind::EndOfFile, "", start) unless char
      return token(TokenKind::Name, read_name, start) if char.ascii_lowercase? || char == CHAR_ESCAPE
      return token(TokenKind::AtKeyword, read_at_keyword, start) if char == CHAR_AT && peek(1).try(&.ascii_lowercase?)
      if char == CHAR_AT && (upper = peek(1)) && upper.ascii_uppercase?
        raise UnexpectedCharacterError.new(start.copy_with(column: start.column + 1), upper)
      end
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
        while (char = peek) && !ORDER_ENDS.includes?(char) && !at?(COMMENT_LINE) && !at?(COMMENT_OPEN)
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
      loop do
        while peek(offset).try(&.whitespace?)
          offset += 1
        end
        break unless peek(offset) == '/' && peek(offset + 1) == '*'

        offset += 2
        until peek(offset).nil? || (peek(offset) == '*' && peek(offset + 1) == '/')
          offset += 1
        end
        offset += 2
      end

      peek(offset) == CHAR_QUOTE
    end

    private def json_value_ahead?(token : Token) : Bool
      return false unless token.keyword == Syntax::Value::WORD_JSON && peek == '('

      offset = past(1, &.whitespace?)
      return true unless peek(offset).try(&.ascii_lowercase?)

      peek(past(offset) { |char| char.ascii_lowercase? || char.ascii_number? || char == CHAR_DASH }) != '('
    end

    private def past(offset : Int32, & : Char -> Bool) : Int32
      while (char = peek(offset)) && yield char
        offset += 1
      end

      offset
    end

    private def read_json_value(result : Array(Token)) : Nil
      open = position
      advance
      result << Token.new(TokenKind::LeftParen, "(", open, false, nil)
      skip_space
      start = position
      result << token(TokenKind::Json, read_json_call(open), start)
    end

    private def read_json_call(open : Position) : String
      depth = 0
      String.build do |io|
        loop do
          char = peek || raise UnclosedError.new(open, "(")
          if char == CHAR_QUOTE
            io << read_quoted
            next
          end
          break if char == ')' && depth.zero?

          depth += 1 if char == '('
          depth -= 1 if char == ')'
          io << char
          advance
        end
      end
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
        loop do
          char = peek
          raise unclosed(start, closing) if char.nil? || char == '\n'
          if char == closing
            break unless closing == CHAR_BACKTICK && peek(1) == CHAR_BACKTICK

            advance
          end

          advance
          if char == CHAR_ESCAPE && closing == CHAR_QUOTE
            at = position
            escaped = peek || raise unclosed(start, closing)
            advance
            json_escape(io, escaped, at)
          else
            io << char
          end
        end
      end

      advance

      text
    end

    private def unclosed(start : Position, closing : Char) : Diagnostics::SheetError
      closing == CHAR_BACKTICK ? UnclosedError.new(start, closing.to_s) : UnclosedStringError.new(start)
    end

    private def json_escape(io : IO, escaped : Char, at : Position) : Nil
      return io << JSON_ESCAPES[escaped] if JSON_ESCAPES.has_key?(escaped)
      return io << escaped if JSON_QUOTED.includes?(escaped)
      return bad_escape(at, escaped.to_s) unless escaped == 'u'

      code = unicode_digits(at) || return
      if 0xD800 <= code <= 0xDBFF
        return bad_escape(at, "u%04x" % code) unless peek == CHAR_ESCAPE && peek(1) == 'u'

        advance
        advance
        low = unicode_digits(at) || return
        return bad_escape(at, "u%04x" % code) unless 0xDC00 <= low <= 0xDFFF

        code = 0x10000 + ((code - 0xD800) << 10) + (low - 0xDC00)
      end
      return bad_escape(at, "u%04x" % code) if 0xDC00 <= code <= 0xDFFF

      io << code.chr
    end

    private def unicode_digits(at : Position) : Int32?
      digits = String.build do |io|
        4.times do
          char = peek
          break unless char && char.hex?

          io << char
          advance
        end
      end
      return bad_escape(at, "u#{digits}") unless digits.size == 4

      digits.to_i(16)
    end

    private def bad_escape(at : Position, escape : String) : Nil
      @escape_errors << EscapeError.new(at, escape)
    end

    private def token(
      kind : TokenKind, text : String, start : Position,
      exact : Bool = false,
    ) : Token
      Token.new(kind, text, start, @spaced, @comment, exact)
    end

    private def at?(text : String) : Bool
      text.each_char_with_index { |char, offset| return false unless peek(offset) == char }

      true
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
      Punctuation::LONGEST_FIRST.find { |text| at?(text) }
    end
  end
end
