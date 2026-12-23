require "./token_nonterminals"
require "./registered_parser"

module Ctt::Parsing
  class TreeRulesParser
    include RegisteredParser
    include TokenNonterminals

    def parse : Array(Syntax::Rule)
      rules = @parsers.rules.rules_in(cursor.expect(TokenKind::LeftBrace))
      rules.each { |rule| refuse(rule) }

      rules
    end

    private def refuse(rule : Syntax::Rule) : Nil
      rule.error.try { |error| recovery.keeping { raise ErrorInExportError.new(error.position) } }
      markers = rule.markers + rule.declarations.compact_map(&.order).map(&.marker)
      markers.each { |marker| recovery.keeping { raise MarkerInExportError.new(marker.position, marker.text) } }
    end
  end
end
