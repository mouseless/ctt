require "./token_nonterminals"
require "./registered_parser"

module Ctt::Parsing
  class RulesParser
    include RegisteredParser
    include TokenNonterminals

    def parse : Syntax::Rules?
      at_rule = cursor.advance
      built = at_rule.text == SheetParser::AT_RULE_SOURCE
      recovery.skipped(at_rule.position, at_rule.text) unless built
      order, default, optional = read_suffix
      recovery.keeping { raise DefaultPlacementError.new(at_rule.position) if default }

      open = cursor.expect(TokenKind::LeftBrace)
      if built
        return Syntax::Rules.new(Syntax::RulesKind::Source, at_rule.position, order, rules_in(open, !optional.nil?))
      end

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
