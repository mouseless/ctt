require "./token_nonterminals"

module Bake::Parsing
  # `property: value;`, with an order, or a child node's block,
  # `ui-route: { path: "orders"; }`.
  class DeclarationParser
    include TokenNonterminals

    LITERALS = {
      "true"  => Syntax::ValueKind::Boolean,
      "false" => Syntax::ValueKind::Boolean,
      "none"  => Syntax::ValueKind::Null,
      "empty" => Syntax::ValueKind::Empty,
    }

    # Declaration names the language keeps for itself, not built yet.
    RESERVED = {"content", "error"}

    # Values that stand alone, with `auto`, a name.
    ALONE = {Syntax::ValueKind::Null, Syntax::ValueKind::Empty, Syntax::ValueKind::Call}

    # Where a nested rule's selector ends, at its block, or a mistyped
    # declaration does.
    BLOCK_ENDS = {TokenKind::LeftBrace, TokenKind::Semicolon, TokenKind::RightBrace, TokenKind::EndOfFile}

    # Tokens that start a value: one right after another joins them.
    VALUE_STARTS = {TokenKind::Text, TokenKind::Number, TokenKind::Name}

    # Calls with a railroad of their own, each by its parser; any other is
    # `<call>`.
    @own_calls : Hash(String, Proc(Token, Syntax::Value))

    def initialize(@parsers : ParserRegistry)
      @own_calls = {Functions::Select::NAME => ->(name : Token) { parse_select(name) }}
    end

    # A declaration; a node's, `ui-route: !theme { ... }`, stops at its `{`,
    # whose block is a rule of its own.
    def parse : Syntax::Declaration
      property = cursor.expect_name
      raise Diagnostics::NotSupportedError.new(property.position, property.text) if RESERVED.includes?(property.text)

      path = [property.text]
      while cursor.accept?(TokenKind::Dot)
        path << cursor.expect_name.text
      end

      cursor.expect_assignment
      return parse_node(path.join('.'), property) if node_ahead?

      values = [parse_value]
      check_after_value
      while cursor.accept?(TokenKind::Comma)
        values << parse_value
        check_after_value
      end
      check_alone(values)
      order, default = read_suffix
      raise Diagnostics::NotSupportedError.new(property.position, "!default") if default

      cursor.end_statement

      Syntax::Declaration.new(path.join('.'), values, property.position, order)
    end

    # `auto`, `none`, `empty` and a call stand alone, never in a list.
    private def check_alone(values : Array(Syntax::Value)) : Nil
      return if values.size < 2

      values.each do |value|
        next unless value.kind.in?(ALONE) || (value.kind.name? && value.text == Baking::ValueChecker::AUTO)

        raise StandAloneError.new(value.position, value.kind.call? ? "#{value.text}()" : value.text)
      end
    end

    # A node's order, if any, up to its `{`.
    private def parse_node(property : String, at : Token) : Syntax::Declaration
      order, default = read_suffix
      raise Diagnostics::NotSupportedError.new(at.position, "!default") if default

      value = Syntax::Value.new(Syntax::ValueKind::Block, "{…}", cursor.current.position)

      Syntax::Declaration.new(property, [value], at.position, order)
    end

    # A node's `{`, maybe after its order.
    private def node_ahead? : Bool
      offset = 0
      while cursor.peek(offset).kind.order?
        offset += 1
      end

      cursor.peek(offset).kind.left_brace?
    end

    # A declaration starts with its property's path, `name.name`, then `:`;
    # a selector opening a block before any `;` or `}` starts a nested
    # rule, so `flag true;` stays a declaration missing its `:`.
    def rule_ahead? : Bool
      return true unless cursor.current.kind.name?

      offset = 1
      while cursor.peek(offset).kind.dot? && cursor.peek(offset + 1).kind.name?
        offset += 2
      end
      return false if cursor.peek(offset).kind.colon?

      until cursor.peek(offset).kind.in?(BLOCK_ENDS)
        offset += 1
      end

      cursor.peek(offset).kind.left_brace?
    end

    # `name: `, whitespace after the `:` telling a declaration from a
    # pseudo-extension, `name:first-child`.
    def declaration_ahead? : Bool
      cursor.current.kind.name? && attached_to?(cursor.peek, TokenKind::Colon) && cursor.peek(2).spaced
    end

    # Values bake doesn't build yet: function calls and JSON.
    private def unbuilt_value(token : Token) : Nil
      raise BracketListError.new(token.position) if token.kind.left_bracket?

      if token.kind.json? && token.text.starts_with?('{')
        raise Diagnostics::NotSupportedError.new(token.position, "{…}")
      end

      return unless token.kind.name?
      return unless attached_to?(cursor.peek, TokenKind::LeftParen) && !Functions.built?(token.text)

      unless Functions::DESIGNED.includes?(token.text)
        raise UnknownFunctionError.new(token.position, token.text, Functions::DESIGNED)
      end

      raise Diagnostics::NotSupportedError.new(token.position, "#{token.text}()")
    end

    # After a value, what the language never takes: texts side by side, and
    # a call after its value, `"x".title()`.
    private def check_after_value : Nil
      current = cursor.current
      if VALUE_STARTS.includes?(current.kind) && !next_declaration?(current)
        raise JoinedTextsError.new(current.position)
      end

      raise PostfixCallError.new(current.position, cursor.peek.text) if current.kind.dot? && !current.spaced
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

    # `<call>`, `exclude("Sale")`: a built function and its arguments, or a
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

    # `<select>`, `select(child.marked, child.other)`: selectors, not values.
    private def parse_select(name : Token) : Syntax::Value
      cursor.advance
      selectors = [@parsers.selector.parse]
      while cursor.accept?(TokenKind::Comma)
        selectors << @parsers.selector.parse
      end
      cursor.expect(TokenKind::RightParen, ")")

      Syntax::Value.new(Syntax::ValueKind::Call, name.text, name.position, selectors: selectors)
    end

    # One of a function's arguments: an item, or a call it takes; `auto`,
    # `none`, `empty` and any other call stand alone.
    private def parse_argument(function : Functions::Function) : Syntax::Value
      token = cursor.current
      call = token.kind.name? && attached_to?(cursor.peek, TokenKind::LeftParen)
      if call && !function.calls.includes?(token.text) && Functions::DESIGNED.includes?(token.text)
        raise StandAloneError.new(token.position, "#{token.text}()")
      end

      value = parse_value
      alone = value.kind.null? || value.kind.empty? || (value.kind.name? && value.text == Baking::ValueChecker::AUTO)
      raise StandAloneError.new(value.position, value.text) if alone

      value
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
