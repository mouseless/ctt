module Bake
  class SheetParser
    DEFINE  = "define"
    IMPORT  = "import"
    CONFIG  = "config"
    TARGETS = {"annotations", "relations", "slots", "components"}

    def initialize(@parsers : ParserRegistry)
    end

    def parse : Sheet
      definitions = [] of AnnotationDefinition
      items = [] of Target | Import | ConfigBlock
      until cursor.at_end?
        if cursor.word?(DEFINE)
          definitions.concat(@parsers.defines.parse)
        elsif cursor.word?(IMPORT)
          items << parse_import
        elsif cursor.word?(CONFIG)
          items << @parsers.configs.parse
        elsif target_start?
          items << parse_target
        else
          cursor.fail(cursor.current, "expected '#{IMPORT}', '#{CONFIG}', '#{DEFINE}' or a target (#{TARGETS.join(", ")}), found #{cursor.describe(cursor.current)}")
        end
      end

      Sheet.new(definitions, items)
    end

    private def parse_import : Import
      cursor.advance
      cursor.fail(cursor.current, "expected a path in quotes, found #{cursor.describe(cursor.current)}") unless cursor.current.kind.text?
      path = cursor.advance
      cursor.expect(TokenKind::Semicolon, ";")

      Import.new(path.text, path.position)
    end

    private def parse_target : Target
      kind = cursor.advance
      open = cursor.expect(TokenKind::LeftBrace, "{")
      rules = [] of Rule
      cursor.until_closed(open) { rules << @parsers.rules.parse }

      Target.new(kind.text, kind.position, rules)
    end

    private def target_start? : Bool
      cursor.current.kind.name? && TARGETS.includes?(cursor.current.text)
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
