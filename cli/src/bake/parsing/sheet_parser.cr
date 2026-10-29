module Bake::Parsing
  class SheetParser
    DEFINE  = "define"
    LAYER   = "layer"
    IMPORT  = "import"
    CONFIG  = "config"
    EXPORT  = "export"
    TARGETS = {"annotations", "relations", "slots", "components"}

    def initialize(@parsers : ParserRegistry)
    end

    def parse : Syntax::Sheet
      definitions = [] of Syntax::AnnotationDefinition
      items = [] of Syntax::Target | Syntax::Import | Syntax::ConfigBlock | Syntax::ExportBlock | Syntax::LayerEntry | Syntax::Source
      until cursor.at_end?
        if cursor.word?(DEFINE) && cursor.peek.kind.name? && cursor.peek.text == LAYER
          items.concat(@parsers.layers.parse)
        elsif cursor.word?(DEFINE)
          case defined = @parsers.defines.parse
          in Syntax::Source                      then items << defined
          in Array(Syntax::AnnotationDefinition) then definitions.concat(defined)
          end
        elsif cursor.word?(IMPORT)
          items << parse_import
        elsif cursor.word?(CONFIG)
          items << @parsers.configs.parse
        elsif cursor.word?(EXPORT)
          start = cursor.advance
          items << Syntax::ExportBlock.new(@parsers.configs.parse_body, start.position)
        elsif target_start?
          items << parse_target
        else
          cursor.fail(cursor.current, "expected '#{IMPORT}', '#{CONFIG}', '#{EXPORT}', '#{DEFINE}' or a target (#{TARGETS.join(", ")}), found #{cursor.describe(cursor.current)}")
        end
      end

      Syntax::Sheet.new(definitions, items)
    end

    private def parse_import : Syntax::Import
      cursor.advance
      cursor.fail(cursor.current, "expected a path in quotes, found #{cursor.describe(cursor.current)}") unless cursor.current.kind.text?

      path = cursor.advance
      cursor.expect(TokenKind::Semicolon, ";")

      Syntax::Import.new(path.text, path.position)
    end

    private def parse_target : Syntax::Target
      kind = cursor.advance
      order, default = @parsers.orders.parse
      cursor.fail(kind, "'!default' goes on declarations") if default

      open = cursor.expect(TokenKind::LeftBrace, "{")
      rules = [] of Syntax::Rule
      cursor.until_closed(open) { rules << @parsers.rules.parse }

      Syntax::Target.new(kind.text, kind.position, order, rules)
    end

    private def target_start? : Bool
      cursor.current.kind.name? && TARGETS.includes?(cursor.current.text)
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
