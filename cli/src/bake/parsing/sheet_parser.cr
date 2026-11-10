module Bake::Parsing
  # A sheet: its at-rules, each read by its parser, and its comments.
  class SheetParser
    REQUIRE  = "@require"
    CONFIG   = "@config"
    IMPORT   = "@import"
    SOURCE   = "@source"
    MAP      = "@map"
    TARGET   = "@target"
    EXPORT   = "@export"
    AT_RULES = [REQUIRE, CONFIG, IMPORT, SOURCE, MAP, TARGET, EXPORT]

    def initialize(@parsers : ParserRegistry)
    end

    def parse : Syntax::Sheet
      items = [] of Syntax::Item
      until cursor.at_end?
        @parsers.recovering { parse_item(items) }
      end

      Syntax::Sheet.new([] of Syntax::AnnotationDefinition, items, @parsers.warnings)
    end

    # Each at-rule to its parser.
    private def parse_item(items : Array(Syntax::Item)) : Nil
      at_rule = cursor.current
      unless at_rule.kind.at_keyword?
        raise ExpectedError.new(at_rule.position, "an at-rule (#{AT_RULES.join(", ")})", cursor.describe(at_rule))
      end

      case at_rule.text
      when REQUIRE then items << @parsers.require.parse
      when CONFIG  then items << @parsers.config.parse
      when IMPORT  then items.concat(@parsers.import.parse)
      when EXPORT  then items.concat(@parsers.export.parse)
      when SOURCE, MAP, TARGET
        if followed_by?(TokenNonterminals::SCHEMA)
          @parsers.schema.parse.try { |schema| items << schema }
        elsif followed_by?(TokenNonterminals::TREE)
          @parsers.tree.parse.try { |tree| items << tree }
        elsif rules = @parsers.rules.parse
          items << rules
        end
      else
        raise UnknownAtRuleError.new(at_rule.position, at_rule.text, AT_RULES)
      end
    end

    # `@source schema` or `@source tree`, not `@source { ... }`.
    private def followed_by?(word : String) : Bool
      cursor.peek.kind.name? && cursor.peek.text == word
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
