require "./token_nonterminals"
require "./registered_parser"

module Ctt::Parsing
  # `@source schema { ... }`, adding to the source schema; the target
  # schema's is skipped whole.
  class SchemaParser
    include RegisteredParser
    include TokenNonterminals

    def parse : Syntax::Source?
      at_rule = cursor.advance
      cursor.advance
      if at_rule.text == SheetParser::TARGET
        recovery.skipped(at_rule.position, "#{at_rule.text} #{SCHEMA}")
        cursor.skip_statement

        return nil
      end

      Syntax::Source.new(SCHEMA, at_rule.position, nil, nil, @parsers.schema_block.parse)
    end
  end
end
