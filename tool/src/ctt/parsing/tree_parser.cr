require "./token_nonterminals"
require "./registered_parser"

module Ctt::Parsing
  class TreeParser
    include RegisteredParser
    include TokenNonterminals

    EMPTY_TREE = "{}"

    def parse : Syntax::Source?
      at_rule = cursor.advance
      cursor.advance
      json = read_json
      if at_rule.text == SheetParser::AT_RULE_TARGET
        recovery.skipped(at_rule.position, "#{at_rule.text} #{FILE_TREE}")

        return nil
      end

      Syntax::Source.new(Syntax::TreeName::Source, Syntax::FileKind::Tree, at_rule.position, nil, json)
    end

    private def read_json : Syntax::SettingValue
      if cursor.current.kind.left_brace? && cursor.peek.kind.right_brace?
        open = cursor.advance
        cursor.advance

        return Syntax::SettingValue.new(EMPTY_TREE, open.position)
      end

      unless cursor.current.kind.json?
        raise ExpectedError.new(cursor.current.position, "a tree as JSON", cursor.describe(cursor.current))
      end

      json = cursor.advance

      Syntax::SettingValue.new(json.text, json.position)
    end
  end
end
