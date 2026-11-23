require "./token_nonterminals"
require "./registered_parser"

module Ctt::Parsing
  # `property: value;`, with an order, or a child node's block,
  # `ui-route: { path: "orders"; }`.
  class DeclarationParser
    include RegisteredParser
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

    # A declaration; a node's, `ui-route: !derived { ... }`, stops at its `{`,
    # whose block is a rule of its own.
    def parse : Syntax::Declaration
      property = @parsers.token.name
      raise Diagnostics::NotSupportedError.new(property.position, property.text) if RESERVED.includes?(property.text)

      cursor.expect_assignment
      return parse_node(property.text, property) if node_ahead?

      values = parse_values
      order, default, optional = read_suffix
      optional.try { |marker| raise OptionalPlacementError.new(marker) }
      default.try { |marker| raise Diagnostics::NotSupportedError.new(marker, "!default") }

      cursor.end_statement

      Syntax::Declaration.new(property.text, values, property.position, order)
    end

    # `<values>`, or `<entries>`, each a key, then its value.
    private def parse_values : Array(Syntax::Value)
      values = cursor.separated { parse_value }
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
        next unless value.kind.in?(ALONE) || value.auto?

        raise StandAloneError.new(value.position, value.kind.call? ? "#{value.text}()" : value.text)
      end
    end

    # A node's key, node type's name and order, if any, up to its `{`; a
    # key and a type with no block, `"new" tag;`, end there.
    private def parse_node(property : String, at : Token) : Syntax::Declaration
      parts = parse_parts
      order, default, optional = read_suffix
      optional.try { |marker| raise OptionalPlacementError.new(marker) }
      default.try { |marker| raise Diagnostics::NotSupportedError.new(marker, "!default") }
      return Syntax::Declaration.new(property, [block(parts)], at.position, order) if cursor.current.kind.left_brace?

      cursor.end_statement
      key = parts.find { |part| part.kind.text? || part.kind.call? }.not_nil!
      others = parts - [key]
      keyed = key.copy_with(args: others)
      # A call keeps its arguments: its key and type are an entry's.
      keyed = Syntax::Value.new(Syntax::ValueKind::Entry, key.text, key.position, [key] + others) if key.kind.call?

      Syntax::Declaration.new(property, [keyed], at.position, order)
    end

    # A list's next node, after a comma, up to its `{`.
    def parse_next_node : Syntax::Value
      block(parse_parts)
    end

    # `"new" tag`: the key, the node's ID, then the node type's name, each
    # optional.
    private def parse_parts : Array(Syntax::Value)
      parts = [] of Syntax::Value
      parts << @parsers.value.parse if cursor.current.kind.text? || call_at?(0)
      parts << read_item if type_ahead?(0)

      parts
    end

    private def block(parts : Array(Syntax::Value)) : Syntax::Value
      Syntax::Value.new(Syntax::ValueKind::Block, "{…}", cursor.current.position, parts)
    end

    # A node's `{`, maybe after its key, its node type's name and its order;
    # or a key and a type alone, `"new" tag;`.
    private def node_ahead? : Bool
      offset = key_size
      keyed = offset > 0
      if type_ahead?(offset)
        return true if keyed && cursor.peek(offset + 1).kind.in?(NODE_ENDS)

        offset += 1
      end

      while cursor.peek(offset).kind.order?
        offset += 1
      end

      cursor.peek(offset).kind.left_brace?
    end

    # The tokens a key takes: text, or a call, to its `)`.
    private def key_size : Int32
      return 1 if cursor.current.kind.text?
      return 0 unless call_at?(0)

      offset = 1
      depth = 0
      loop do
        kind = cursor.peek(offset).kind
        depth += 1 if kind.left_paren?
        depth -= 1 if kind.right_paren?
        return 0 if kind.end_of_file?

        offset += 1
        return offset if depth == 0
      end
    end

    private def call_at?(offset : Int32) : Bool
      cursor.peek(offset).kind.name? && cursor.attached?(TokenKind::LeftParen, offset + 1)
    end

    # Where a key and a type with no block end.
    NODE_ENDS = {TokenKind::Semicolon, TokenKind::RightBrace}

    # A node type's name, not a call, nor `true` or `false`, a hash entry's
    # value: `"on" true`.
    private def type_ahead?(offset : Int32) : Bool
      token = cursor.peek(offset)

      token.kind.name? && !Syntax::Value::BOOLEANS.has_key?(token.text) && !cursor.peek(offset + 1).kind.left_paren?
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
      cursor.current.kind.name? && cursor.attached?(TokenKind::Colon, 1) && cursor.peek(2).spaced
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
      token.kind.name? && cursor.attached?(TokenKind::Colon, 1)
    end
  end
end
