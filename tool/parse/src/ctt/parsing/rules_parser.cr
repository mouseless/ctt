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
      order, default, allowances = read_suffix
      default.try { |at| recovery.keeping { raise DefaultPlacementError.new(at) } }

      open = cursor.expect(TokenKind::LeftBrace)
      allowed = allowances.flat_map(&.codes).to_set
      kind = KINDS[at_rule.text]
      rules = rules_in(open, allowed)
      refuse_errors(rules) if kind.map?

      Syntax::Rules.new(kind, at_rule.position, order, rules)
    end

    private def refuse_errors(rules : Array(Syntax::Rule)) : Nil
      rules.each do |rule|
        error = rule.error || next

        recovery.keeping { raise ErrorInMapError.new(error.position) }
      end
    end

    def rules_in(open : Token, allowed : Set(String) = Set(String).new) : Array(Syntax::Rule)
      recovery.collected(open) do
        raise DeclarationOutsideRuleError.new(cursor.current.position) if @parsers.declaration.declaration_ahead?

        @parsers.rule.parse(allowed: allowed)
      end.flatten
    end
  end
end
