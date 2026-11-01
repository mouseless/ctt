module Bake::Parsing
  class TokenCursor
    getter index = 0

    def initialize(@tokens : Array(Token))
    end

    def current : Token
      @tokens[@index]
    end

    def peek : Token
      @tokens[@index + 1]? || @tokens.last
    end

    def at_end? : Bool
      current.kind.end_of_file?
    end

    def advance : Token
      token = current
      @index += 1 unless token.kind.end_of_file?

      token
    end

    def accept?(kind : TokenKind) : Bool
      return false unless current.kind == kind

      advance

      true
    end

    def word?(text : String) : Bool
      current.kind.name? && current.text == text
    end

    def expect(kind : TokenKind, text : String) : Token
      fail(current, "expected '#{text}', found #{describe(current)}") unless current.kind == kind

      advance
    end

    def expect_name : Token
      fail(current, "expected a name, found #{describe(current)}") unless current.kind.name?

      advance
    end

    def expect_assignment : Nil
      colon = expect(TokenKind::Colon, ":")
      fail(colon, "expected whitespace after ':'") unless current.spaced
    end

    # Every setting and declaration ends with ';', the last one in a block too.
    def end_statement : Nil
      return if accept?(TokenKind::Semicolon)

      fail(current, "expected ';' before '}'") if current.kind.right_brace?
      fail(current, "expected ';', found #{describe(current)}")
    end

    def until_closed(open : Token, &) : Nil
      until accept?(TokenKind::RightBrace)
        fail(open, "unclosed '#{open.text}'") if at_end?
        yield
      end
    end

    def text_since(start : Int32) : String
      String.build do |io|
        @tokens[start...@index].each_with_index do |token, offset|
          io << ' ' if offset > 0 && token.spaced
          if token.kind.text?
            token.text.inspect(io)
          elsif token.kind.name?
            escaped(io, token.text)
          else
            io << token.text
          end
        end
      end
    end

    # A name as a sheet writes it: a character a plain name can't hold gets
    # its `\` back.
    private def escaped(io : IO, name : String) : Nil
      name.each_char do |char|
        io << Tokenizer::ESCAPE unless char.ascii_lowercase? || char.ascii_number? || char == Tokenizer::DASH
        io << char
      end
    end

    def describe(token : Token) : String
      token.kind.end_of_file? ? "end of file" : "'#{token.text}'"
    end

    def fail(token : Token, problem : String) : NoReturn
      fail_at(token.position, problem)
    end

    def fail_at(position : Position, problem : String) : NoReturn
      raise Diagnostics::SheetError.new(position, problem)
    end
  end
end
