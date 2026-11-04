module Bake::Parsing
  # `property: value;`, with an order, and after `add: x` a block of
  # declarations editing what it added.
  class DeclarationParser
    LITERALS = {"true" => Syntax::ValueKind::Boolean, "false" => Syntax::ValueKind::Boolean, "none" => Syntax::ValueKind::Null}

    # The names of `l`, which a template follows: ``l`Save` ``.
    LOCALIZE = {"l", "l10n", "localize"}

    # Tokens that start a value: one right after another joins them.
    VALUE_STARTS = {TokenKind::Text, TokenKind::Template, TokenKind::Number, TokenKind::Name}

    def initialize(@parsers : ParserRegistry)
    end

    def parse : Syntax::Declaration
      raise NestedRuleError.new(cursor.current.position) if nested_rule?

      property = cursor.expect_name
      path = [property.text]
      while cursor.accept?(TokenKind::Dot)
        path << cursor.expect_name.text
      end

      if property.text == Baking::Compiler::REMOVE && cursor.current.kind.semicolon?
        cursor.end_statement
        return Syntax::Declaration.new(property.text, Syntax::Value.new(Syntax::ValueKind::Empty, "", property.position), property.position, nil, [] of Syntax::Declaration)
      end

      cursor.expect_assignment
      value = parse_value
      unbuilt_after_value
      order, default = @parsers.orders.parse
      raise Diagnostics::NotSupportedError.new(property.position, "!default") if default

      block = [] of Syntax::Declaration
      if cursor.current.kind.left_brace?
        open = cursor.advance
        cursor.until_closed(open) { @parsers.recovering { block << parse unless cursor.accept?(TokenKind::Semicolon) } }
      else
        cursor.end_statement
      end

      Syntax::Declaration.new(path.join('.'), value, property.position, order, block)
    end

    # A declaration starts with its property's name; a selector there, or a
    # name opening a block, starts a nested rule.
    private def nested_rule? : Bool
      !cursor.current.kind.name? || cursor.peek.kind.left_brace?
    end

    # Values bake doesn't build yet: function calls, ``l`…` `` and JSON.
    private def unbuilt_value(token : Token) : Nil
      raise BracketedListError.new(token.position) if token.kind.left_bracket?
      raise Diagnostics::NotSupportedError.new(token.position, "{…}") if token.kind.left_brace? || (token.kind.json? && token.text.starts_with?('{'))
      return unless token.kind.name?
      raise Diagnostics::NotSupportedError.new(token.position, "#{token.text}()") if attached_to?(cursor.peek, TokenKind::LeftParen)
      raise Diagnostics::NotSupportedError.new(token.position, "#{token.text}`…`") if LOCALIZE.includes?(token.text) && attached_to?(cursor.peek, TokenKind::Template)
    end

    # After a value: texts side by side, `.title()` conversions and lists.
    private def unbuilt_after_value : Nil
      current = cursor.current
      raise Diagnostics::NotSupportedError.new(current.position, "… …") if VALUE_STARTS.includes?(current.kind) && !next_declaration?(current)
      raise Diagnostics::NotSupportedError.new(current.position, "…, …") if current.kind.comma?
      raise Diagnostics::NotSupportedError.new(current.position, ".#{cursor.peek.text}()") if current.kind.dot? && !current.spaced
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
      kind = case token.kind
             when .text?   then Syntax::ValueKind::Text
             when .number? then Syntax::ValueKind::Number
             when .name?   then LITERALS[token.text]? || Syntax::ValueKind::Name
             else               raise ExpectedError.new(token.position, "a value", cursor.describe(token))
             end
      cursor.advance

      Syntax::Value.new(kind, token.text, token.position)
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
