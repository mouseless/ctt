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

        declaration = @parsers.declaration.parse
        rule.declarations << declaration
        next unless declaration.value.kind.block?

        parse(node_rule(rule, declaration), rules)
        while cursor.accept?(TokenKind::Comma)
          declaration.values << @parsers.declaration.parse_next_node
          parse(node_rule(rule, declaration), rules)
        end
      end
    end

    private def node_rule(rule : Syntax::Rule, declaration : Syntax::Declaration) : Syntax::Rule
      held = rule.selectors.map(&.holding(declaration.property, cursor.current.position))
      orders = rule.orders + [declaration.order].compact

      Syntax::Rule.new(
        held,
        [] of Syntax::Declaration,
        cursor.current.position,
        nil,
        orders,
        true,
        optional: rule.optional,
      )
    end

    private def error_ahead? : Bool
      cursor.current.kind.at_keyword? && cursor.current.text == ERROR
    end
  end
end
