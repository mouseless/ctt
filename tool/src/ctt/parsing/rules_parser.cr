require "./token_nonterminals"
require "./registered_parser"

module Ctt::Parsing
  class RulesParser
    include RegisteredParser
    include TokenNonterminals

    KINDS = {
      SheetParser::AT_RULE_SOURCE => Syntax::RulesKind::Source,
      SheetParser::AT_RULE_MAP    => Syntax::RulesKind::Map,
      SheetParser::AT_RULE_TARGET => Syntax::RulesKind::Target,
    }

    def parse : Syntax::Rules
      at_rule = cursor.advance
      order, default, optional = read_suffix
      recovery.keeping { raise DefaultPlacementError.new(at_rule.position) if default }

      open = cursor.expect(TokenKind::LeftBrace)
      Syntax::Rules.new(KINDS[at_rule.text], at_rule.position, order, rules_in(open, !optional.nil?))
    end

    private def rules_in(open : Token, optional : Bool) : Array(Syntax::Rule)
      recovery.collected(open) do
        raise DeclarationOutsideRuleError.new(cursor.current.position) if @parsers.declaration.declaration_ahead?

        @parsers.rule.parse(optional: optional)
      end.flatten
    end
  end
end
