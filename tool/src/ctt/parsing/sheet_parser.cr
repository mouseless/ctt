require "./registered_parser"

module Ctt::Parsing
  class SheetParser
    include RegisteredParser

    AT_RULE_REQUIRE = "@require"
    AT_RULE_CONFIG  = "@config"
    AT_RULE_IMPORT  = "@import"
    AT_RULE_SOURCE  = "@source"
    AT_RULE_MAP     = "@map"
    AT_RULE_TARGET  = "@target"
    AT_RULE_EXPORT  = "@export"
    AT_RULE_LAYER   = "@layer"
    AT_RULES        = [
      AT_RULE_REQUIRE, AT_RULE_CONFIG, AT_RULE_LAYER, AT_RULE_IMPORT,
      AT_RULE_SOURCE, AT_RULE_MAP, AT_RULE_TARGET, AT_RULE_EXPORT,
    ]

    @readers : Hash(String, Proc(Array(Syntax::Item)))

    def initialize(@parsers : ParserRegistry)
      @readers = {
        AT_RULE_REQUIRE => -> { [@parsers.require.parse.as(Syntax::Item)] },
        AT_RULE_CONFIG  => -> { [@parsers.config.parse.as(Syntax::Item)] },
        AT_RULE_LAYER   => -> { @parsers.layer.parse.map(&.as(Syntax::Item)) },
        AT_RULE_IMPORT  => -> { @parsers.import.parse.map(&.as(Syntax::Item)) },
        AT_RULE_SOURCE  => -> { parse_tree_part },
        AT_RULE_MAP     => -> { parse_tree_part },
        AT_RULE_TARGET  => -> { parse_tree_part },
        AT_RULE_EXPORT  => -> { @parsers.export.parse.map(&.as(Syntax::Item)) },
      }
    end

    def parse : Syntax::Sheet
      items = [] of Syntax::Item
      until cursor.at_end?
        recovery.recovering { parse_item(items) }
      end

      Syntax::Sheet.new(items, recovery.warnings)
    end

    private def parse_item(items : Array(Syntax::Item)) : Nil
      at_rule = cursor.current
      unless at_rule.kind.at_keyword?
        raise ExpectedError.new(at_rule.position, "an at-rule (#{AT_RULES.join(", ")})", cursor.describe(at_rule))
      end

      reader = @readers[at_rule.text]? || raise UnknownAtRuleError.new(at_rule.position, at_rule.text, AT_RULES)

      items.concat(reader.call)
    end

    private def parse_tree_part : Array(Syntax::Item)
      item = if followed_by?(TokenNonterminals::FILE_SCHEMA)
               @parsers.schema.parse
             elsif followed_by?(TokenNonterminals::FILE_TREE)
               @parsers.tree.parse
             else
               @parsers.rules.parse
             end

      item ? [item.as(Syntax::Item)] : [] of Syntax::Item
    end

    private def followed_by?(word : String) : Bool
      cursor.word?(word, 1)
    end
  end
end
