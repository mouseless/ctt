require "./token_nonterminals"

module Ctt::Parsing
  # `<value>`: an item, `auto`, `none`, `empty` or a call, and a call's
  # arguments.
  class ValueParser
    include TokenNonterminals

    LITERALS = {
      "true"  => Syntax::ValueKind::Boolean,
      "false" => Syntax::ValueKind::Boolean,
      "none"  => Syntax::ValueKind::Null,
      "empty" => Syntax::ValueKind::Empty,
    }

    # Calls with a railroad of their own, each by its parser; any other is
    # `<call>`.
    @own_calls : Hash(String, Proc(Token, Syntax::Value))

    def initialize(@parsers : ParserRegistry)
      @own_calls = {
        Functions::Select::NAME => ->(name : Token) { @parsers.select.parse(name) },
        Functions::Attr::NAME   => ->(name : Token) { parse_attr(name) },
      }
    end

    def parse : Syntax::Value
      token = cursor.current
      unbuilt(token)
      return parse_call if call_ahead?

      read_item
    end

    # Values cttt doesn't build yet: function calls and JSON.
    private def unbuilt(token : Token) : Nil
      raise BracketListError.new(token.position) if token.kind.left_bracket?

      if token.kind.json? && token.text.starts_with?('{')
        raise Diagnostics::NotSupportedError.new(token.position, "{…}")
      end

      return unless token.kind.name?
      return unless call_ahead? && !Functions.built?(token.text)

      unless Functions::DESIGNED.includes?(token.text)
        raise UnknownFunctionError.new(token.position, token.text, Functions::DESIGNED)
      end

      raise Diagnostics::NotSupportedError.new(token.position, "#{token.text}()")
    end

    # `<call>`, `remove("Sale")`: a built function and its arguments, or a
    # call with a railroad of its own.
    private def parse_call : Syntax::Value
      name = cursor.advance
      @own_calls[name.text]?.try { |parse| return parse.call(name) }

      function = Functions[name.text]
      cursor.advance
      arguments = [parse_argument(function)]
      while cursor.accept?(TokenKind::Comma)
        arguments << parse_argument(function)
      end
      cursor.expect(TokenKind::RightParen, ")")

      Syntax::Value.new(Syntax::ValueKind::Call, name.text, name.position, arguments)
    end

    # `<attr>`: `attr(name)`, its fallback after a comma; `of` isn't built
    # yet.
    private def parse_attr(name : Token) : Syntax::Value
      cursor.expect(TokenKind::LeftParen, "(")
      attribute = cursor.expect_name
      arguments = [Syntax::Value.new(Syntax::ValueKind::Name, attribute.text, attribute.position)]
      current = cursor.current
      raise Diagnostics::NotSupportedError.new(current.position, OF) if current.kind.name? && current.text == OF

      arguments << parse_argument(Functions[name.text]) if cursor.accept?(TokenKind::Comma)
      cursor.expect(TokenKind::RightParen, ")")

      Syntax::Value.new(Syntax::ValueKind::Call, name.text, name.position, arguments)
    end

    OF = "of"

    # One of a function's arguments: an item, or a call it takes; `auto`,
    # `none`, `empty` and any other call stand alone.
    private def parse_argument(function : Functions::Function) : Syntax::Value
      token = cursor.current
      if call_ahead? && !function.calls.includes?(token.text) && Functions::DESIGNED.includes?(token.text)
        raise StandAloneError.new(token.position, "#{token.text}()")
      end

      value = parse
      alone = value.kind.null? || value.kind.empty? ||
              (value.kind.name? && value.text == Transforming::ValueChecker::AUTO)
      raise StandAloneError.new(value.position, value.text) if alone

      value
    end

    # A name with its `(` right after it.
    private def call_ahead? : Bool
      cursor.current.kind.name? && cursor.peek.kind.left_paren? && !cursor.peek.spaced
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
