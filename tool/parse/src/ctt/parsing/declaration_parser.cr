require "./token_nonterminals"
require "./registered_parser"

module Ctt::Parsing
  class DeclarationParser
    include RegisteredParser
    include TokenNonterminals

    ALONE = {Syntax::ValueKind::None, Syntax::ValueKind::Empty}

    BLOCK_ENDS = {TokenKind::LeftBrace, TokenKind::Semicolon, TokenKind::RightBrace, TokenKind::EndOfFile}

    VALUE_STARTS = {TokenKind::Text, TokenKind::Number, TokenKind::Name}
    KEYS         = {Syntax::ValueKind::Text, Syntax::ValueKind::Call}

    NODE_ENDS = {TokenKind::Semicolon, TokenKind::RightBrace}

    getter block_order : Syntax::OrderSpec? = nil

    def parse : Syntax::Declaration
      custom = cursor.current.kind.custom_attribute?
      property = custom ? cursor.advance : @parsers.token.attribute_name(@parsers.token.name)

      cursor.expect_assignment
      return parse_node(property.text, property) if !custom && (node_ahead? || block_in_list?)

      current = cursor.current
      raise ExpectedValueError.new(current.position, current.text.strip) if current.kind.order?

      values = parse_values
      values.each { |value| refuse_custom(value) } if custom
      order, default, allowances = read_suffix
      allowances.first?.try { |marker| raise MarkerPlacementError.new(marker.position, marker.text) }

      cursor.end_statement

      Syntax::Declaration.new(property.text, values, property.position, order, default: default, exact: property.exact)
    end

    def parse_custom_values : Array(Syntax::Value)
      current = cursor.current
      raise Diagnostics::NotSupportedError.new(current.position, "[…]") if current.kind.left_bracket?
      raise BareJsonError.new(current.position) if current.kind.json?

      parse_values
    end

    private def refuse_custom(value : Syntax::Value) : Nil
      raise CustomAutoError.new(value.position) if value.kind.name? && value.auto?
    end

    private def parse_values : Array(Syntax::Value)
      values = cursor.separated { parse_value }
      check_alone(values)

      values
    end

    private def parse_value : Syntax::Value
      value = @parsers.value.parse
      check_after_value
      if KEYS.includes?(value.kind) && value_ahead?
        entry = @parsers.value.parse
        check_after_value
        value = Syntax::Value.new(Syntax::ValueKind::Entry, value.text, value.position, [value, entry])
      end

      return value unless item_default_ahead?

      value.copy_with(default: read_suffix[1])
    end

    private def item_default_ahead? : Bool
      offset = 0
      while cursor.peek(offset).kind.order?
        return false unless cursor.peek(offset).text.strip == OrderSyntax::KEYWORD_DEFAULT

        offset += 1
      end

      offset > 0 && cursor.peek(offset).kind.comma?
    end

    private def value_ahead? : Bool
      current = cursor.current

      VALUE_STARTS.includes?(current.kind) && !next_declaration?(current)
    end

    private def check_alone(values : Array(Syntax::Value)) : Nil
      return if values.size < 2

      values.each do |value|
        editing = value.kind.call? && Functions::EDITING.includes?(value.text)
        next unless value.kind.in?(ALONE) || value.auto? || editing

        raise StandAloneError.new(value.position, value.kind.call? ? "#{value.text}()" : value.text)
      end
    end

    private def parse_node(property : String, at : Token) : Syntax::Declaration
      declared = order_ahead
      node, @block_order = parse_next_node
      cursor.end_statement unless node.kind.block? || cursor.current.kind.comma?

      Syntax::Declaration.new(property, [node], at.position, declared, exact: at.exact)
    end

    def parse_next_node : {Syntax::Value, Syntax::OrderSpec?}
      parts = parse_parts
      order, default, allowances = read_suffix
      allowances.first?.try { |marker| raise MarkerPlacementError.new(marker.position, marker.text) }
      if cursor.current.kind.left_brace?
        default.try { |at| raise DefaultBeforeBlockError.new(at) }

        return {block(parts, default_after_block), order}
      end
      cursor.end_statement if order && cursor.current.kind.comma?

      {bare_node(parts, default), nil}
    end

    def end_block : Nil
      order, _, allowances = read_suffix
      allowances.first?.try { |marker| raise MarkerPlacementError.new(marker.position, marker.text) }
      cursor.end_statement if order && cursor.current.kind.comma?
    end

    def end_node_list : Nil
      cursor.end_statement
    end

    private def default_after_block : Position?
      offset = 0
      depth = 0
      loop do
        kind = cursor.peek(offset).kind
        return nil if kind.end_of_file?

        depth += 1 if kind.left_brace?
        depth -= 1 if kind.right_brace?
        offset += 1
        break if depth == 0
      end
      while (token = cursor.peek(offset)).kind.order?
        return token.position if token.text.strip == OrderSyntax::KEYWORD_DEFAULT

        offset += 1
      end
    end

    private def order_ahead : Syntax::OrderSpec?
      offset = 0
      depth = 0
      closed = false
      found = nil.as(Syntax::OrderSpec?)
      loop do
        token = cursor.peek(offset)
        kind = token.kind
        return found if kind.end_of_file? || depth == 0 && (kind.semicolon? || kind.right_brace?)

        if depth == 0
          return found if closed && !kind.order? && !kind.comma?

          found = declared_order(token) || found if kind.order?
          found = nil if kind.comma? || kind.left_brace?
          closed = false if kind.comma?
        end
        depth += 1 if kind.left_brace? || kind.left_paren?
        depth -= 1 if kind.right_brace? || kind.right_paren?
        closed = true if depth == 0 && kind.right_brace?
        offset += 1
      end
    end

    private def declared_order(token : Token) : Syntax::OrderSpec?
      word = token.text.strip
      return nil if word == OrderSyntax::KEYWORD_DEFAULT || word == OrderSyntax::KEYWORD_OPTIONAL
      return nil if word.starts_with?(OrderSyntax::PREFIX_ALLOW)

      parse_order(token.text, token.position.copy_with(column: token.position.column + 1))
    rescue Diagnostics::SheetError
      nil
    end

    private def bare_node(parts : Array(Syntax::Value), default : Position?) : Syntax::Value
      raise ExpectedError.new(cursor.current.position, "a node", cursor.describe(cursor.current)) if parts.empty?

      key = parts.find { |part| part.kind.text? || part.kind.call? } || return unkeyed(parts, default)
      others = parts - [key]
      return key.copy_with(default: default) if others.empty?

      Syntax::Value.new(Syntax::ValueKind::Entry, key.text, key.position, [key] + others, default: default)
    end

    private def unkeyed(parts : Array(Syntax::Value), default : Position?) : Syntax::Value
      return parts.first.copy_with(default: default) if parts.size == 1

      parts.last.copy_with(args: parts[0...-1], default: default)
    end

    private def block_in_list? : Bool
      offset = 0
      depth = 0
      listed = false
      loop do
        kind = cursor.peek(offset).kind
        return false if depth == 0 && kind.in?(NODE_ENDS) || kind.end_of_file?
        return true if depth == 0 && listed && kind.left_brace?

        listed ||= depth == 0 && kind.comma?
        depth += 1 if kind.left_paren?
        depth -= 1 if kind.right_paren?
        offset += 1
      end
    end

    private def parse_parts : Array(Syntax::Value)
      return [parse_value] if entry_ahead?

      parts = [] of Syntax::Value
      parts << @parsers.value.parse if cursor.current.kind.text? || call_at?(0) || literal_at?(0)
      parts << read_item if auto_type_at?(0)
      parts << read_item if type_ahead?(0)

      parts
    end

    private def literal_at?(offset : Int32) : Bool
      token = cursor.peek(offset)

      token.kind.number? || token.kind.name? && Syntax::Value::BOOLEANS.has_key?(token.text)
    end

    private def entry_ahead? : Bool
      offset = key_size
      offset > 0 && cursor.peek(offset).kind.in?(VALUE_STARTS) && !type_ahead?(offset)
    end

    private def block(parts : Array(Syntax::Value), default : Position?) : Syntax::Value
      Syntax::Value.new(Syntax::ValueKind::Block, "{…}", cursor.current.position, parts, default: default)
    end

    private def node_ahead? : Bool
      offset = key_size
      keyed = offset > 0
      if auto_type_at?(offset)
        return true if cursor.peek(offset + 2).kind.in?(NODE_ENDS) || cursor.peek(offset + 2).kind.comma?

        offset += 1
      end
      if type_ahead?(offset)
        return true if keyed && cursor.peek(offset + 1).kind.in?(NODE_ENDS)

        offset += 1
      end

      while cursor.peek(offset).kind.order?
        offset += 1
      end

      cursor.peek(offset).kind.left_brace?
    end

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

    private def auto_type_at?(offset : Int32) : Bool
      token = cursor.peek(offset)

      token.kind.name? && !token.exact && token.text == Syntax::Value::WORD_AUTO && type_ahead?(offset + 1)
    end

    private def type_ahead?(offset : Int32) : Bool
      token = cursor.peek(offset)

      token.kind.name? && !Syntax::Value::BOOLEANS.has_key?(token.text) && !cursor.peek(offset + 1).kind.left_paren?
    end

    def rule_ahead? : Bool
      return true unless cursor.current.kind.name?

      offset = 1
      while cursor.peek(offset).kind.dot? && cursor.peek(offset + 1).kind.name?
        offset += 2
      end
      return false if cursor.peek(offset).kind.colon? && !pseudo_extension_ahead?(offset)

      until cursor.peek(offset).kind.in?(BLOCK_ENDS)
        offset += 1
      end

      cursor.peek(offset).kind.left_brace?
    end

    private def pseudo_extension_ahead?(offset : Int32) : Bool
      !cursor.peek(offset).spaced && cursor.attached?(TokenKind::Name, offset + 1)
    end

    def declaration_ahead? : Bool
      cursor.current.kind.name? && cursor.attached?(TokenKind::Colon, 1) && cursor.peek(2).spaced
    end

    private def check_after_value : Nil
      current = cursor.current
      raise PostfixCallError.new(current.position, cursor.peek.text) if current.kind.dot? && !current.spaced
    end

    private def next_declaration?(token : Token) : Bool
      token.kind.name? && cursor.attached?(TokenKind::Colon, 1)
    end
  end
end
