module Bake::Parsing
  class Tokenizer
    COMMENT_OPEN  = "/*"
    COMMENT_CLOSE = "*/"
    COMMENT_LINE  = "//"
    QUOTE         = '"'
    BACKTICK      = '`'
    ESCAPE        = '\\'
    AT            = '@'
    DASH          = '-'
    ORDER_MARK    = '!'
    ORDER_ENDS    = {'{', '}', ';', '!', '\n'}
    JSON_OPEN     = '{'
    JSON_CLOSE    = '}'

    def initialize(source : String, @file : String)
      @chars = source.chars
      @index = 0
      @line = 1
      @column = 1
      @spaced = false
      @comment = nil.as(String?)
      @line_comment = false
    end

    # A mistake reading the sheet, an unclosed string or comment, say: the
    # sheet ends there.
    getter ended : Diagnostics::SheetError? = nil

    # Every token, up to the end of the sheet, or of what reads.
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

    # Whitespace and comments up to the next token. A comment on the line of
    # the token before it is a side note, never the next token's.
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

    # Up to the line's end; consecutive ones join into one comment, by a
    # space.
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
      return token(TokenKind::Name, read_name, start) if char.ascii_lowercase? || char == ESCAPE
      return token(TokenKind::AtKeyword, read_at_keyword, start) if char == AT && peek(1).try(&.ascii_lowercase?)
      return token(TokenKind::Text, read_text(start, QUOTE), start) if char == QUOTE
      return token(TokenKind::Name, read_text(start, BACKTICK), start, exact: true) if char == BACKTICK
      return token(TokenKind::CustomProperty, read_custom_property, start) if custom_property_start?
      return token(TokenKind::Number, read_number, start) if number_start?
      return token(TokenKind::Order, read_order, start) if char == ORDER_MARK
      return token(TokenKind::Json, read_json(start), start) if json_start?

      symbol = Symbols.longest(@chars, @index) || raise UnexpectedCharacterError.new(start, char)
      symbol.size.times { advance }

      token(Symbols::TABLE[symbol], symbol, start)
    end

    # `@source`, a name after '@', as CSS writes an at-rule.
    private def read_at_keyword : String
      advance

      "#{AT}#{read_name}"
    end

    # `12`, or `-3` with its sign.
    private def number_start? : Bool
      char = peek || return false

      char.ascii_number? || (char == DASH && !!peek(1).try(&.ascii_number?))
    end

    # `--base-namespace`, as CSS writes a custom property.
    private def custom_property_start? : Bool
      peek == DASH && peek(1) == DASH && !!peek(2).try { |char| char.ascii_lowercase? || char == ESCAPE }
    end

    private def read_custom_property : String
      2.times { advance }

      "#{DASH}#{DASH}#{read_name}"
    end

    private def read_name : String
      String.build do |io|
        read_segment(io)
        while peek == DASH
          dashes = peek(1) == DASH ? 2 : 1
          break unless peek(dashes).try { |char| char.ascii_lowercase? || char.ascii_number? || char == ESCAPE }

          dashes.times { io << DASH; advance }
          read_segment(io)
        end
      end
    end

    # `\` makes the next character part of the name, whatever it is, as in
    # CSS: `order\.line` is the name `order.line`.
    private def read_segment(io : IO) : Nil
      while (char = peek)
        if char == ESCAPE && (escaped = peek(1))
          advance
          char = escaped
        elsif !(char.ascii_lowercase? || char.ascii_number?)
          break
        end

        io << char
        advance
      end
    end

    # An order runs from '!' to the end of its clause; `TokenNonterminals.order` splits it.
    private def read_order : String
      advance
      String.build do |io|
        while (char = peek) && !ORDER_ENDS.includes?(char) && !at?(COMMENT_LINE)
          io << char
          advance
        end
      end
    end

    # `12`, `-3`, `1.5`.
    private def read_number : String
      String.build do |io|
        if peek == DASH
          io << DASH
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

    # A '{' whose first token is a string opens JSON, read whole to its
    # matching '}' and parsed later; no other block starts with a string.
    private def json_start? : Bool
      return false unless peek == JSON_OPEN

      offset = 1
      while peek(offset).try(&.whitespace?)
        offset += 1
      end

      peek(offset) == QUOTE
    end

    private def read_json(start : Position) : String
      depth = 0
      String.build do |io|
        loop do
          char = peek || raise UnclosedError.new(start, "{")
          if char == QUOTE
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

    # A JSON string as written, escapes and quotes included.
    private def read_quoted : String
      String.build do |io|
        io << QUOTE
        advance
        until peek == QUOTE
          char = peek || return io.to_s
          io << char
          advance
          if char == ESCAPE && (escaped = peek)
            io << escaped
            advance
          end
        end

        io << QUOTE
        advance
      end
    end

    # A string, or a name between backticks, as the tree writes it: `` `List<T>` ``.
    private def read_text(start : Position, closing : Char) : String
      advance
      text = String.build do |io|
        until peek == closing
          char = peek
          raise UnclosedStringError.new(start) if char.nil? || char == '\n'

          advance
          if char == ESCAPE
            io << (peek || raise UnclosedStringError.new(start))
            advance
          else
            io << char
          end
        end
      end

      advance

      text
    end

    private def token(kind : TokenKind, text : String, start : Position, exact : Bool = false) : Token
      Token.new(kind, text, start, @spaced, @comment, exact)
    end

    private def at?(text : String) : Bool
      text.each_char.with_index.all? { |char, offset| peek(offset) == char }
    end

    private def peek(offset : Int32 = 0) : Char?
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
  end
end
