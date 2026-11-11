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
    LAYER    = "@layer"
    AT_RULES = [REQUIRE, CONFIG, LAYER, IMPORT, SOURCE, MAP, TARGET, EXPORT]

    # Each at-rule, by what reads it into the sheet's items.
    @readers : Hash(String, Proc(Array(Syntax::Item)))

    def initialize(@parsers : ParserRegistry)
      @readers = {
        REQUIRE => -> { [@parsers.require.parse.as(Syntax::Item)] },
        CONFIG  => -> { [@parsers.config.parse.as(Syntax::Item)] },
        LAYER   => -> { @parsers.layer.parse.map(&.as(Syntax::Item)) },
        IMPORT  => -> { @parsers.import.parse.map(&.as(Syntax::Item)) },
        SOURCE  => -> { parse_tree_part },
        MAP     => -> { parse_tree_part },
        TARGET  => -> { parse_tree_part },
        EXPORT  => -> { @parsers.export.parse.map(&.as(Syntax::Item)) },
      }
    end

    def parse : Syntax::Sheet
      items = [] of Syntax::Item
      until cursor.at_end?
        @parsers.recovering { parse_item(items) }
      end

      Syntax::Sheet.new(items, @parsers.warnings)
    end

    # Each at-rule to its parser.
    private def parse_item(items : Array(Syntax::Item)) : Nil
      at_rule = cursor.current
      unless at_rule.kind.at_keyword?
        raise ExpectedError.new(at_rule.position, "an at-rule (#{AT_RULES.join(", ")})", cursor.describe(at_rule))
      end

      reader = @readers[at_rule.text]? || raise UnknownAtRuleError.new(at_rule.position, at_rule.text, AT_RULES)

      items.concat(reader.call)
    end

    # `@source`, `@map` or `@target`: a schema, a tree, or rules.
    private def parse_tree_part : Array(Syntax::Item)
      item = if followed_by?(TokenNonterminals::SCHEMA)
               @parsers.schema.parse
             elsif followed_by?(TokenNonterminals::TREE)
               @parsers.tree.parse
             else
               @parsers.rules.parse
             end

      item ? [item.as(Syntax::Item)] : [] of Syntax::Item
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
