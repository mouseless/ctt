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

    # Tokens that start a value: one right after a key makes a hash entry.
    VALUE_STARTS = {TokenKind::Text, TokenKind::Number, TokenKind::Name}
    # What a hash entry's key is: text, or a call giving it.
    KEYS = {Syntax::ValueKind::Text, Syntax::ValueKind::Call}

    def initialize(@parsers : ParserRegistry)
    end

    # A declaration; a node's, `ui-route: !derived { ... }`, stops at its `{`,
    # whose block is a rule of its own.
    def parse : Syntax::Declaration
      property = cursor.expect_name
      raise Diagnostics::NotSupportedError.new(property.position, property.text) if RESERVED.includes?(property.text)

      cursor.expect_assignment
      return parse_node(property.text, property) if node_ahead?

      values = parse_values
      order, default = read_suffix
      default.try { |marker| raise Diagnostics::NotSupportedError.new(marker, "!default") }

      cursor.end_statement

      Syntax::Declaration.new(property.text, values, property.position, order)
    end

    # `<values>`, or `<entries>`, each a key, then its value.
    private def parse_values : Array(Syntax::Value)
      values = [parse_value]
      while cursor.accept?(TokenKind::Comma)
        values << parse_value
      end
      check_alone(values)

      values
    end

    # A value, or a hash entry: `"page title" "Order"`.
    private def parse_value : Syntax::Value
      value = @parsers.value.parse
      check_after_value
      return value unless KEYS.includes?(value.kind) && value_ahead?

      entry = @parsers.value.parse
      check_after_value

      Syntax::Value.new(Syntax::ValueKind::Entry, value.text, value.position, [value, entry])
    end

    private def value_ahead? : Bool
      current = cursor.current

      VALUE_STARTS.includes?(current.kind) && !next_declaration?(current)
    end

    # `auto`, `none`, `empty` and a call stand alone, never in a list.
    private def check_alone(values : Array(Syntax::Value)) : Nil
      return if values.size < 2

      values.each do |value|
        next unless value.kind.in?(ALONE) || (value.kind.name? && value.text == Transforming::ValueChecker::AUTO)

        raise StandAloneError.new(value.position, value.kind.call? ? "#{value.text}()" : value.text)
      end
    end

    # A node's key, node type's name and order, if any, up to its `{`; a
    # key and a type with no block, `"new" tag;`, end there.
    private def parse_node(property : String, at : Token) : Syntax::Declaration
      parts = parse_parts
      order, default = read_suffix
      default.try { |marker| raise Diagnostics::NotSupportedError.new(marker, "!default") }
      return Syntax::Declaration.new(property, [block(parts)], at.position, order) if cursor.current.kind.left_brace?

      cursor.end_statement
      key = parts.find(&.kind.text?).not_nil!

      Syntax::Declaration.new(property, [key.copy_with(args: parts - [key])], at.position, order)
    end

    # A list's next node, after a comma, up to its `{`.
    def parse_next_node : Syntax::Value
      block(parse_parts)
    end

    # `"new" tag`: the key, the node's ID, then the node type's name, each
    # optional.
    private def parse_parts : Array(Syntax::Value)
      parts = [] of Syntax::Value
      parts << @parsers.value.parse if cursor.current.kind.text?
      parts << read_item if type_ahead?(0)

      parts
    end

    private def block(parts : Array(Syntax::Value)) : Syntax::Value
      Syntax::Value.new(Syntax::ValueKind::Block, "{…}", cursor.current.position, parts)
    end

    # A node's `{`, maybe after its key, its node type's name and its order;
    # or a key and a type alone, `"new" tag;`.
    private def node_ahead? : Bool
      keyed = cursor.current.kind.text?
      offset = keyed ? 1 : 0
      if type_ahead?(offset)
        return true if keyed && cursor.peek(offset + 1).kind.in?(NODE_ENDS)

        offset += 1
      end
      while cursor.peek(offset).kind.order?
        offset += 1
      end

      cursor.peek(offset).kind.left_brace?
    end

    # Where a key and a type with no block end.
    NODE_ENDS = {TokenKind::Semicolon, TokenKind::RightBrace}

    # A node type's name, not a call, nor `true` or `false`, a hash entry's
    # value: `"on" true`.
    private def type_ahead?(offset : Int32) : Bool
      token = cursor.peek(offset)

      token.kind.name? && !BOOLEANS.includes?(token.text) && !cursor.peek(offset + 1).kind.left_paren?
    end

    BOOLEANS = {"true", "false"}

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

    # After a value, what the language never takes: a call after its value,
    # `"x".title()`.
    private def check_after_value : Nil
      current = cursor.current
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
