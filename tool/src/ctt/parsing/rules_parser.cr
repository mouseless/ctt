require "./token_nonterminals"
require "./registered_parser"

module Ctt::Parsing
  # `@source { ... }`, `@map` and `@target`: an at-rule's rules, after an
  # order. One cttt doesn't build yet, `@map` or `@target`, is still parsed,
  # so its syntax errors show, then skipped with a warning.
  class RulesParser
    include RegisteredParser
    include TokenNonterminals

    def parse : Syntax::Target?
      at_rule = cursor.advance
      built = at_rule.text == SheetParser::SOURCE
      recovery.skipped(at_rule.position, at_rule.text) unless built
      order, default, optional = read_suffix
      recovery.keeping { raise DefaultPlacementError.new(at_rule.position) if default }

      open = cursor.expect(TokenKind::LeftBrace)
      return Syntax::Target.new(at_rule.text.lchop, at_rule.position, order, rules_in(open, !optional.nil?)) if built

      recovery.unbuilt { rules_in(open, !optional.nil?) }
    end

    private def rules_in(open : Token, optional : Bool) : Array(Syntax::Rule)
      recovery.collected(open) do
        raise DeclarationOutsideRuleError.new(cursor.current.position) if @parsers.declaration.declaration_ahead?

        @parsers.rule.parse(optional: optional)
      end.flatten
    end
  end
end
