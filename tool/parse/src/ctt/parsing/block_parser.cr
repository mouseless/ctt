require "./registered_parser"

module Ctt::Parsing
  class BlockParser
    include RegisteredParser

    ERROR = "@error"

    def parse(rule : Syntax::Rule, rules : Array(Syntax::Rule)) : Nil
      open = cursor.expect(TokenKind::LeftBrace)
      rules << rule
      recovery.statements(open) do
        next if cursor.accept?(TokenKind::Semicolon)

        if error_ahead?
          raise Diagnostics::NotSupportedError.new(cursor.current.position, cursor.current.text)
        end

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
      )
    end

    private def error_ahead? : Bool
      cursor.current.kind.at_keyword? && cursor.current.text == ERROR
    end
  end
end
