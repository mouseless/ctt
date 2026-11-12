require "./token_nonterminals"

module Bake::Parsing
  # `@source tree { "classes": [...] }`: a tree written in place, as JSON; the
  # target tree's is skipped.
  class TreeParser
    include TokenNonterminals

    def initialize(@parsers : ParserRegistry)
    end

    def parse : Syntax::Source?
      at_rule = cursor.advance
      cursor.advance
      unless cursor.current.kind.json?
        raise ExpectedError.new(cursor.current.position, "a tree as JSON", cursor.describe(cursor.current))
      end

      json = cursor.advance
      if at_rule.text == SheetParser::TARGET
        @parsers.skipped(at_rule.position, "#{at_rule.text} #{TREE}")

        return nil
      end

      Syntax::Source.new(TREE, at_rule.position, nil, Syntax::SettingValue.new(json.text, json.position))
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
