module Bake::Parsing
  # `property: value;`, with an order, or a child node's block,
  # `ui-route: { path: "orders"; }`.
  class DeclarationParser
    LITERALS = {
      "true"  => Syntax::ValueKind::Boolean,
      "false" => Syntax::ValueKind::Boolean,
      "none"  => Syntax::ValueKind::Null,
      "empty" => Syntax::ValueKind::Empty,
    }

    # The functions built so far; any other call isn't supported yet.
    FUNCTIONS = {"exclude"}

    # Tokens that start a value: one right after another joins them.
    VALUE_STARTS = {TokenKind::Text, TokenKind::Number, TokenKind::Name}

    def initialize(@parsers : ParserRegistry)
    end

    def parse : Syntax::Declaration
      raise NestedRuleError.new(cursor.current.position) if nested_rule?

      property = cursor.expect_name
      path = [property.text]
      while cursor.accept?(TokenKind::Dot)
        path << cursor.expect_name.text
      end

      cursor.expect_assignment
      return parse_node(path.join('.'), property) if cursor.current.kind.left_brace?

      values = [parse_value]
      unbuilt_after_value
      while cursor.accept?(TokenKind::Comma)
        values << parse_value
        unbuilt_after_value
      end
      order, default = @parsers.order.parse
      raise Diagnostics::NotSupportedError.new(property.position, "!default") if default

      cursor.end_statement

      Syntax::Declaration.new(path.join('.'), values, property.position, order, [] of Syntax::Declaration)
    end

    # `ui-route: { path: "orders"; }`: a child node, its declarations in the
    # block.
    private def parse_node(property : String, at : Token) : Syntax::Declaration
      open = cursor.advance
      block = [] of Syntax::Declaration
      cursor.until_closed(open) { @parsers.recovering { block << parse unless cursor.accept?(TokenKind::Semicolon) } }
      value = Syntax::Value.new(Syntax::ValueKind::Block, "{…}", open.position)

      Syntax::Declaration.new(property, [value], at.position, nil, block)
    end

    # A declaration starts with its property's name; a selector there, or a
    # name opening a block, starts a nested rule.
    private def nested_rule? : Bool
      !cursor.current.kind.name? || cursor.peek.kind.left_brace?
    end

    # Values bake doesn't build yet: function calls and JSON.
    private def unbuilt_value(token : Token) : Nil
      raise BracketedListError.new(token.position) if token.kind.left_bracket?
      if token.kind.json? && token.text.starts_with?('{')
        raise Diagnostics::NotSupportedError.new(token.position, "{…}")
      end

      return unless token.kind.name?
      if attached_to?(cursor.peek, TokenKind::LeftParen) && !FUNCTIONS.includes?(token.text)
        raise Diagnostics::NotSupportedError.new(token.position, "#{token.text}()")
      end
    end

    # After a value: texts side by side and `.title()` conversions.
    private def unbuilt_after_value : Nil
      current = cursor.current
      if VALUE_STARTS.includes?(current.kind) && !next_declaration?(current)
        raise Diagnostics::NotSupportedError.new(current.position, "… …")
      end

      if current.kind.dot? && !current.spaced
        raise Diagnostics::NotSupportedError.new(current.position, ".#{cursor.peek.text}()")
      end
    end

    # `title: …` after a value missing its ';' starts the next declaration, not
    # a second text.
    private def next_declaration?(token : Token) : Bool
      token.kind.name? && attached_to?(cursor.peek, TokenKind::Colon)
    end

    private def attached_to?(token : Token, kind : TokenKind) : Bool
      token.kind == kind && !token.spaced
    end

    private def parse_value : Syntax::Value
      token = cursor.current
      unbuilt_value(token)
      return parse_call if token.kind.name? && attached_to?(cursor.peek, TokenKind::LeftParen)

      kind = case token.kind
             when .text?   then Syntax::ValueKind::Text
             when .number? then Syntax::ValueKind::Number
             when .name?   then LITERALS[token.text]? || Syntax::ValueKind::Name
             else               raise ExpectedError.new(token.position, "a value", cursor.describe(token))
             end
      cursor.advance

      Syntax::Value.new(kind, token.text, token.position)
    end

    # `exclude("Sale")`: a function and its one argument.
    private def parse_call : Syntax::Value
      name = cursor.advance
      cursor.advance
      argument = parse_value
      cursor.expect(TokenKind::RightParen, ")")

      Syntax::Value.new(Syntax::ValueKind::Call, name.text, name.position, [argument])
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
