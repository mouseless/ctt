require "./token_nonterminals"
require "./registered_parser"

module Ctt::Parsing
  class SchemaParser
    include RegisteredParser
    include TokenNonterminals

    def parse : Syntax::TreeInput
      at_rule = cursor.advance
      cursor.advance
      block = @parsers.schema_block.parse(SchemaBlockParser::Within::Schema)

      Syntax::TreeInput.new(
        Syntax::TreeName.parse(at_rule.text.lchop),
        Syntax::FileKind::Schema,
        at_rule.position,
        nil,
        nil,
        block,
      )
    end
  end
end
