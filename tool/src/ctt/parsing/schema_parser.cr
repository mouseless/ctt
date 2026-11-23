require "./token_nonterminals"
require "./registered_parser"

module Ctt::Parsing
  class SchemaParser
    include RegisteredParser
    include TokenNonterminals

    def parse : Syntax::Source?
      at_rule = cursor.advance
      cursor.advance
      if at_rule.text == SheetParser::AT_RULE_TARGET
        recovery.skipped(at_rule.position, "#{at_rule.text} #{FILE_SCHEMA}")
        cursor.skip_statement

        return nil
      end

      Syntax::Source.new(FILE_SCHEMA, at_rule.position, nil, nil, @parsers.schema_block.parse)
    end
  end
end
