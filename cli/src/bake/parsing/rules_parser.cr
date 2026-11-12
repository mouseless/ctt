require "./token_nonterminals"

module Bake::Parsing
  # `@source { ... }`, `@map` and `@target`: an at-rule's rules, after an
  # order. One bake doesn't build yet, `@map` or `@target`, is still parsed,
  # so its syntax errors show, then skipped with a warning.
  class RulesParser
    include TokenNonterminals

    def initialize(@parsers : ParserRegistry)
    end

    def parse : Syntax::Target?
      at_rule = cursor.advance
      built = at_rule.text == SheetParser::SOURCE
      @parsers.skipped(at_rule.position, at_rule.text) unless built
      order, default = read_suffix
      @parsers.keeping { raise DefaultPlacementError.new(at_rule.position) if default }

      open = cursor.expect(TokenKind::LeftBrace, "{")
      return Syntax::Target.new(at_rule.text.lchop, at_rule.position, order, rules_in(open)) if built

      @parsers.unbuilt { rules_in(open) }
    end

    # The rules up to the `}` closing `open`; a declaration among them is
    # missing its rule.
    private def rules_in(open : Token) : Array(Syntax::Rule)
      rules = [] of Syntax::Rule
      cursor.until_closed(open) do
        @parsers.recovering do
          raise DeclarationOutsideRuleError.new(cursor.current.position) if @parsers.declaration.declaration_ahead?

          rules.concat(@parsers.rule.parse)
        end
      end

      rules
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
