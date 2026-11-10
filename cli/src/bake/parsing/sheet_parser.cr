module Bake::Parsing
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

    private def parse_item(items : Array(Syntax::Item)) : Nil
      at_rule = cursor.current
      raise ExpectedError.new(at_rule.position, "an at-rule (#{AT_RULES.join(", ")})", cursor.describe(at_rule)) unless at_rule.kind.at_keyword?

      case at_rule.text
      when REQUIRE then items << parse_require
      when CONFIG  then items << @parsers.configs.parse
      when IMPORT  then items.concat(@parsers.imports.parse_import)
      when EXPORT  then items.concat(@parsers.imports.parse_export)
      when SOURCE, MAP, TARGET
        if followed_by?(ImportParser::SCHEMA)
          parse_schema
        elsif followed_by?(ImportParser::TREE)
          parse_tree.try { |tree| items << tree }
        elsif rules = parse_rules
          items << rules
        end
      else
        raise Diagnostics::UnknownNameError.new(at_rule.position, "at-rule", at_rule.text, AT_RULES)
      end
    end

    private def parse_require : Syntax::Require
      cursor.advance
      raise ExpectedError.new(cursor.current.position, "a path in quotes", cursor.describe(cursor.current)) unless cursor.current.kind.text?

      path = cursor.advance
      @parsers.keeping { cursor.expect(TokenKind::Semicolon, ";") }

      Syntax::Require.new(path.text, path.position)
    end

    # `@source schema { ... }` adds to the source schema; nothing in it is
    # built yet. A target schema is skipped whole.
    private def parse_schema : Nil
      at_rule = cursor.advance
      cursor.advance
      open = cursor.expect(TokenKind::LeftBrace, "{")
      if at_rule.text == TARGET
        @parsers.skipped(at_rule.position, "#{TARGET} #{ImportParser::SCHEMA}")
        return cursor.skip_block(open)
      end

      cursor.until_closed(open) do
        @parsers.recovering { raise Diagnostics::NotSupportedError.new(cursor.current.position, "#{SOURCE} #{ImportParser::SCHEMA}") }
      end
    end

    # `@source tree { "types": [...] }`: a tree written in place, as JSON. The
    # target tree's is skipped whole.
    private def parse_tree : Syntax::Source?
      at_rule = cursor.advance
      cursor.advance
      raise ExpectedError.new(cursor.current.position, "a tree as JSON", cursor.describe(cursor.current)) unless cursor.current.kind.json?

      json = cursor.advance
      if at_rule.text == TARGET
        @parsers.skipped(at_rule.position, "#{TARGET} #{ImportParser::TREE}")

        return nil
      end

      Syntax::Source.new(ImportParser::TREE, json.position, nil, Syntax::SettingValue.new(json.text, json.position))
    end

    # A block of rules. One bake doesn't build yet, `@map` or `@target`, is
    # still parsed, so its syntax errors show, then skipped with a warning.
    private def parse_rules : Syntax::Target?
      at_rule = cursor.advance
      built = at_rule.text == SOURCE
      @parsers.skipped(at_rule.position, at_rule.text) unless built
      order, default = @parsers.orders.parse
      @parsers.keeping { raise DefaultPlacementError.new(at_rule.position) if default }

      open = cursor.expect(TokenKind::LeftBrace, "{")
      return Syntax::Target.new(at_rule.text.lchop, at_rule.position, order, parse_block(open)) if built

      @parsers.unbuilt { parse_block(open) }
    end

    # The rules up to the `}` closing `open`.
    private def parse_block(open : Token) : Array(Syntax::Rule)
      rules = [] of Syntax::Rule
      cursor.until_closed(open) { @parsers.recovering { rules.concat(@parsers.rules.parse) } }

      rules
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
