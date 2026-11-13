module Bake::Parsing
  class TokenCursor
    getter index = 0

    def initialize(@tokens : Array(Token))
    end

    def current : Token
      @tokens[@index]
    end

    def peek(offset : Int32 = 1) : Token
      @tokens[@index + offset]? || @tokens.last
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
      raise ExpectedError.new(current.position, "'#{text}'", describe(current)) unless current.kind == kind

      advance
    end

    # Whether the current token is a `kind` with no whitespace before it, as
    # `(` right after a call's name.
    def attached?(kind : TokenKind) : Bool
      current.kind == kind && !current.spaced
    end

    # The name right after `marker`, `.x`, `#x` or `::x`, with no whitespace
    # between.
    def expect_attached_name(marker : Token) : Token
      name = current
      raise NameAfterMarkerError.new(name.position, marker.text) if name.spaced || !name.kind.name?

      advance
    end

    def expect_name : Token
      raise ExpectedError.new(current.position, "a name", describe(current)) unless current.kind.name?

      advance
    end

    def expect_assignment : Nil
      colon = expect(TokenKind::Colon, ":")
      raise SpaceAfterColonError.new(colon.position) unless current.spaced
    end

    # Every setting and declaration ends with ';', the last one in a block too.
    def end_statement : Nil
      return if accept?(TokenKind::Semicolon)

      raise SemicolonBeforeBraceError.new(current.position) if current.kind.right_brace?

      raise ExpectedError.new(current.position, "';'", describe(current))
    end

    # After a syntax error, skips to where parsing can start again: past the
    # next `;` or `{ ... }` block at this depth, or up to the `}` closing the
    # enclosing block, which its parser then reads.
    def recover : Nil
      depth = 0
      until at_end?
        kind = current.kind
        return if kind.right_brace? && depth.zero?

        advance
        depth += 1 if kind.left_brace?
        depth -= 1 if kind.right_brace?
        return if depth.zero? && (kind.semicolon? || kind.right_brace?)
      end
    end

    # The rest of a statement, read but not kept: up to and past its `;`,
    # or a block ending it, `tree { ... }`, to its `}`.
    def skip_statement : Nil
      until at_end? || current.kind.semicolon?
        return skip_block(advance) if current.kind.left_brace?

        advance
      end

      expect(TokenKind::Semicolon, ";")
    end

    # Past the `}` closing `open`, nested blocks included, reading nothing.
    def skip_block(open : Token) : Nil
      depth = 1
      until depth.zero?
        raise UnclosedError.new(open.position, open.text) if at_end?

        kind = advance.kind
        depth += 1 if kind.left_brace?
        depth -= 1 if kind.right_brace?
      end
    end

    def until_closed(open : Token, &) : Nil
      until accept?(TokenKind::RightBrace)
        raise UnclosedError.new(open.position, open.text) if at_end?

        yield
      end
    end

    def text_since(start : Int32) : String
      String.build do |io|
        @tokens[start...@index].each_with_index do |token, offset|
          io << ' ' if offset > 0 && token.spaced
          if token.kind.text?
            token.text.inspect(io)
          elsif token.exact
            io << '`' << token.text << '`'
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
  end
end
