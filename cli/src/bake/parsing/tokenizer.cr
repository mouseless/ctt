module Bake::Parsing
  class Tokenizer
    COMMENT_OPEN  = "/*"
    COMMENT_CLOSE = "*/"
    QUOTE         = '"'
    ESCAPE        = '\\'
    DASH          = '-'
    ORDER_MARK    = '!'
    ORDER_ENDS    = {'{', '}', ';', '!', '\n'}

    def initialize(source : String, @file : String)
      @chars = source.chars
      @index = 0
      @line = 1
      @column = 1
      @spaced = false
      @comment = nil.as(String?)
    end

    def tokens : Array(Token)
      result = [] of Token
      loop do
        skip_space
        token = read_token
        result << token
        return result if token.kind.end_of_file?
      end
    end

    private def skip_space : Nil
      @spaced = false
      @comment = nil
      loop do
        char = peek
        if char && char.whitespace?
          advance
          @spaced = true
        elsif at?(COMMENT_OPEN)
          read_comment
          @spaced = true
        else
          return
        end
      end
    end

    private def read_comment : Nil
      start = position
      COMMENT_OPEN.size.times { advance }
      text = String.build do |io|
        until at?(COMMENT_CLOSE)
          char = peek || raise Diagnostics::SheetError.new(start, "unclosed comment")
          io << char
          advance
        end
      end
      COMMENT_CLOSE.size.times { advance }
      @comment = text.strip
    end

    private def read_token : Token
      start = position
      char = peek
      return token(TokenKind::EndOfFile, "", start) unless char
      return token(TokenKind::Name, read_name, start) if char.ascii_lowercase?
      return token(TokenKind::Text, read_text(start), start) if char == QUOTE
      return token(TokenKind::Order, read_order, start) if char == ORDER_MARK

      symbol = Symbols.longest(@chars, @index) || raise Diagnostics::SheetError.new(start, "unexpected character '#{char}'")
      symbol.size.times { advance }

      token(Symbols::TABLE[symbol], symbol, start)
    end

    private def read_name : String
      String.build do |io|
        read_segment(io)
        while peek == DASH
          dashes = peek(1) == DASH ? 2 : 1
          break unless peek(dashes).try { |char| char.ascii_lowercase? || char.ascii_number? }
          dashes.times { io << DASH; advance }
          read_segment(io)
        end
      end
    end

    private def read_segment(io : IO) : Nil
      while (char = peek) && (char.ascii_lowercase? || char.ascii_number?)
        io << char
        advance
      end
    end

    # An order runs from '!' to the end of its clause; OrderParser splits it.
    private def read_order : String
      advance
      String.build do |io|
        while (char = peek) && !ORDER_ENDS.includes?(char)
          io << char
          advance
        end
      end
    end

    private def read_text(start : Position) : String
      advance
      text = String.build do |io|
        until peek == QUOTE
          char = peek
          raise Diagnostics::SheetError.new(start, "unclosed string") if char.nil? || char == '\n'
          advance
          if char == ESCAPE
            io << (peek || raise Diagnostics::SheetError.new(start, "unclosed string"))
            advance
          else
            io << char
          end
        end
      end
      advance

      text
    end

    private def token(kind : TokenKind, text : String, start : Position) : Token
      Token.new(kind, text, start, @spaced, @comment)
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
