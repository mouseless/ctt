module Bake::Parsing
  # `<block>`, a rule's or a node's `{ ... }`: declarations, nested rules and
  # nodes' blocks, each a rule of its own, and `@error`, not built yet.
  class BlockParser
    ERROR = "@error"

    def initialize(@parsers : ParserRegistry)
    end

    # Into `rules` as written: `rule` takes its declarations up to a nested
    # rule or a node's block, each a rule of its own, and a copy of it those
    # after, so each counts where it stands.
    def parse(rule : Syntax::Rule, rules : Array(Syntax::Rule)) : Nil
      open = cursor.expect(TokenKind::LeftBrace, "{")
      rules << rule
      segment = rule.as(Syntax::Rule?)
      cursor.until_closed(open) do
        @parsers.recovering do
          next if cursor.accept?(TokenKind::Semicolon)

          if cursor.current.kind.custom_property? || error_ahead?
            raise Diagnostics::NotSupportedError.new(cursor.current.position, cursor.current.text)
          end
          if @parsers.declaration.rule_ahead?
            rules.concat(@parsers.rule.parse(rule))
            next segment = nil
          end

          declaration = @parsers.declaration.parse
          unless segment
            segment = rule.copy_with(declarations: [] of Syntax::Declaration)
            rules << segment
          end
          segment.declarations << declaration
          next unless declaration.value.kind.block?

          parse(node_rule(rule, declaration), rules)
          segment = nil
          # `a: { ... }, { ... }`, a list's items, each a value of its own.
          while cursor.accept?(TokenKind::Comma)
            declaration.values << Syntax::Value.new(Syntax::ValueKind::Block, "{…}", cursor.current.position)
            parse(node_rule(rule, declaration), rules)
          end
        end
      end
    end

    # A node's `{ ... }`, a rule of its own on the node its attribute holds,
    # in a list the item it adds, taking the orders around it.
    private def node_rule(rule : Syntax::Rule, declaration : Syntax::Declaration) : Syntax::Rule
      held = rule.selectors.map(&.holding(declaration.property, cursor.current.position))
      orders = rule.orders + [declaration.order].compact

      Syntax::Rule.new(held, [] of Syntax::Declaration, cursor.current.position, nil, orders, true)
    end

    private def error_ahead? : Bool
      cursor.current.kind.at_keyword? && cursor.current.text == ERROR
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
