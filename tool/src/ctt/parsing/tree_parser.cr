require "./token_nonterminals"
require "./registered_parser"

module Ctt::Parsing
  class TreeParser
    include RegisteredParser
    include TokenNonterminals

    def parse : Syntax::Source?
      at_rule = cursor.advance
      cursor.advance
      unless cursor.current.kind.json?
        raise ExpectedError.new(cursor.current.position, "a tree as JSON", cursor.describe(cursor.current))
      end

      json = cursor.advance
      if at_rule.text == SheetParser::AT_RULE_TARGET
        recovery.skipped(at_rule.position, "#{at_rule.text} #{FILE_TREE}")

        return nil
      end

      Syntax::Source.new(FILE_TREE, at_rule.position, nil, Syntax::SettingValue.new(json.text, json.position))
    end
  end
end
