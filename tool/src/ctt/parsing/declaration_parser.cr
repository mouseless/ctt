require "./token_nonterminals"

module Ctt::Parsing
  # `property: value;`, with an order, or a child node's block,
  # `ui-route: { path: "orders"; }`.
  class DeclarationParser
    include TokenNonterminals

    # Declaration names the language keeps for itself, not built yet.
    RESERVED = {"content"}

    # Values that stand alone, with `auto`, a name.
    ALONE = {Syntax::ValueKind::Null, Syntax::ValueKind::Empty, Syntax::ValueKind::Call}

    # Where a nested rule's selector ends, at its block, or a mistyped
    # declaration does.
    BLOCK_ENDS = {TokenKind::LeftBrace, TokenKind::Semicolon, TokenKind::RightBrace, TokenKind::EndOfFile}

    # Tokens that start a value: one right after another joins them.
    VALUE_STARTS = {TokenKind::Text, TokenKind::Number, TokenKind::Name}

    def initialize(@parsers : ParserRegistry)
    end

    # A declaration; a node's, `ui-route: !theme { ... }`, stops at its `{`,
    # whose block is a rule of its own.
    def parse : Syntax::Declaration
      property = cursor.expect_name
      raise Diagnostics::NotSupportedError.new(property.position, property.text) if RESERVED.includes?(property.text)

      cursor.expect_assignment
      return parse_node(property.text, property) if node_ahead?

      values = parse_values
      order, default = read_suffix
      raise Diagnostics::NotSupportedError.new(property.position, "!default") if default

      cursor.end_statement

      Syntax::Declaration.new(property.text, values, property.position, order)
    end

    # `<values>`: a value, or items separated by commas.
    private def parse_values : Array(Syntax::Value)
      values = [@parsers.value.parse]
      check_after_value
      while cursor.accept?(TokenKind::Comma)
        values << @parsers.value.parse
        check_after_value
      end
      check_alone(values)

      values
    end

    # `auto`, `none`, `empty` and a call stand alone, never in a list.
    private def check_alone(values : Array(Syntax::Value)) : Nil
      return if values.size < 2

      values.each do |value|
        next unless value.kind.in?(ALONE) || (value.kind.name? && value.text == Transforming::ValueChecker::AUTO)

        raise StandAloneError.new(value.position, value.kind.call? ? "#{value.text}()" : value.text)
      end
    end

    # A node's key and order, if any, up to its `{`.
    private def parse_node(property : String, at : Token) : Syntax::Declaration
      key = parse_key
      order, default = read_suffix
      raise Diagnostics::NotSupportedError.new(at.position, "!default") if default

      Syntax::Declaration.new(property, [block(key)], at.position, order)
    end

    # A list's next node, after a comma: its key, if any, up to its `{`.
    def parse_next_node : Syntax::Value
      block(parse_key)
    end

    # `"new"`, the key before a node's `{`, its ID.
    private def parse_key : Syntax::Value?
      @parsers.value.parse if cursor.current.kind.text?
    end

    private def block(key : Syntax::Value?) : Syntax::Value
      Syntax::Value.new(Syntax::ValueKind::Block, "{…}", cursor.current.position, key.try { |given| [given] } || [] of Syntax::Value)
    end

    # A node's `{`, maybe after its key and its order.
    private def node_ahead? : Bool
      offset = cursor.current.kind.text? ? 1 : 0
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

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
