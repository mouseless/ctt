require "./registered_parser"

module Ctt::Parsing
  class BlockParser
    include RegisteredParser

    ERROR = "error"

    def parse(rule : Syntax::Rule, rules : Array(Syntax::Rule)) : Nil
      open = cursor.expect(TokenKind::LeftBrace)
      if !rule.block && error_ahead?
        error = declared_error
        if cursor.accept?(TokenKind::RightBrace)
          rules << rule.copy_with(error: error)

          return
        end

        recovery.keeping { refuse_beside(error) }
      end

      rules << rule
      recovery.statements(open) do
        next if cursor.accept?(TokenKind::Semicolon)

        refuse_error(rule) if error_ahead?

        custom = cursor.current.kind.custom_attribute?
        next rules.concat(@parsers.rule.parse(rule)) if !custom && @parsers.declaration.rule_ahead?

        comment = cursor.current.comment
        declaration = @parsers.declaration.parse
        rule.declarations << declaration
        last = declaration.value
        next unless last.kind.block? || cursor.current.kind.comma?

        reason = comment || (rule.reason if declaration.position.line == rule.position.line)
        node_block(rule, declaration, reason, last, @parsers.declaration.block_order, rules) if last.kind.block?
        while cursor.accept?(TokenKind::Comma)
          last, order = @parsers.declaration.parse_next_node
          declaration.values << last
          node_block(rule, declaration, reason, last, order, rules) if last.kind.block?
        end
        @parsers.declaration.end_node_list unless last.kind.block?
      end
    end

    private def node_block(
      rule : Syntax::Rule,
      declaration : Syntax::Declaration,
      reason : String?,
      node : Syntax::Value,
      order : Syntax::OrderSpec?,
      rules : Array(Syntax::Rule),
    ) : Nil
      parse(node_rule(rule, declaration, reason, order, node), rules)
      @parsers.declaration.end_block
    end

    private def node_rule(
      rule : Syntax::Rule,
      declaration : Syntax::Declaration,
      reason : String?,
      order : Syntax::OrderSpec?,
      node : Syntax::Value,
    ) : Syntax::Rule
      at, default, type = cursor.current.position, !node.default.nil?, node.type_name
      held = rule.selectors.map(&.undefaulted.holding(declaration.property, at, default, type))
      orders = rule.orders + [declaration.order, order].compact

      Syntax::Rule.new(
        held,
        [] of Syntax::Declaration,
        cursor.current.position,
        reason,
        orders,
        true,
        allowed: rule.allowed,
        markers: [order].compact.map(&.marker),
      )
    end

    private def declared_error : Syntax::DeclaredError
      at = cursor.advance.position

      Syntax::DeclaredError.new(cursor.advance.text, at)
    end

    private def refuse_beside(error : Syntax::DeclaredError) : NoReturn
      raise ErrorAloneError.new(error.position) unless cursor.current.kind.semicolon?

      raise ExpectedError.new(cursor.current.position, "'}'", cursor.describe(cursor.current))
    end

    private def refuse_error(rule : Syntax::Rule) : NoReturn
      raise ErrorInNodeError.new(cursor.current.position) if rule.block

      raise ErrorAloneError.new(cursor.current.position)
    end

    private def error_ahead? : Bool
      cursor.current.kind.name? && cursor.current.text == ERROR && cursor.peek.kind.text?
    end
  end
end
