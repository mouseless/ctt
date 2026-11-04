module Bake::Parsing
  class SheetParser
    DEFINE  = "define"
    IMPORT  = "import"
    CONFIG  = "config"
    EXPORT  = "export"
    TARGETS = {"annotations", "relations", "slots", "nodes"}
    BUILT   = {"annotations"}
    # Compose targets, where a pseudo-element is a slot.
    COMPOSE = {"slots", "nodes"}

    def initialize(@parsers : ParserRegistry)
    end

    def parse : Syntax::Sheet
      definitions = [] of Syntax::AnnotationDefinition
      items = [] of Syntax::Target | Syntax::Import | Syntax::ConfigBlock | Syntax::ExportBlock | Syntax::LayerEntry | Syntax::Source
      until cursor.at_end?
        @parsers.recovering { parse_item(definitions, items) }
      end

      Syntax::Sheet.new(definitions, items, @parsers.warnings)
    end

    private def parse_item(definitions : Array(Syntax::AnnotationDefinition), items : Array(Syntax::Target | Syntax::Import | Syntax::ConfigBlock | Syntax::ExportBlock | Syntax::LayerEntry | Syntax::Source)) : Nil
      if cursor.word?(DEFINE)
        case defined = @parsers.defines.parse
        in Syntax::Source                      then items << defined
        in Array(Syntax::AnnotationDefinition) then definitions.concat(defined)
        in Array(Syntax::LayerEntry)           then items.concat(defined)
        in Nil
        end
      elsif cursor.word?(IMPORT)
        items << parse_import
      elsif cursor.word?(CONFIG)
        items << @parsers.configs.parse
      elsif cursor.word?(EXPORT)
        start = cursor.advance
        items << Syntax::ExportBlock.new(@parsers.configs.parse_body, start.position)
      elsif target_start?
        target = parse_target
        items << target if BUILT.includes?(target.kind)
      else
        raise ExpectedError.new(cursor.current.position, "'#{IMPORT}', '#{CONFIG}', '#{EXPORT}', '#{DEFINE}' or a target (#{TARGETS.join(", ")})", cursor.describe(cursor.current))
      end
    end

    private def parse_import : Syntax::Import
      cursor.advance
      raise ExpectedError.new(cursor.current.position, "a path in quotes", cursor.describe(cursor.current)) unless cursor.current.kind.text?

      path = cursor.advance
      @parsers.keeping { cursor.expect(TokenKind::Semicolon, ";") }

      Syntax::Import.new(path.text, path.position)
    end

    # A target bake doesn't build yet is still parsed, so its syntax errors
    # show, then skipped with a warning.
    private def parse_target : Syntax::Target
      kind = cursor.advance
      built = BUILT.includes?(kind.text)
      @parsers.skipped(kind.position, kind.text) unless built
      order, default = @parsers.orders.parse
      @parsers.keeping { raise DefaultPlacementError.new(kind.position) if default }

      open = cursor.expect(TokenKind::LeftBrace, "{")
      rules = [] of Syntax::Rule
      parse = -> do
        @parsers.composing(COMPOSE.includes?(kind.text)) do
          cursor.until_closed(open) { @parsers.recovering { rules.concat(@parsers.rules.parse) } }
        end
      end
      built ? parse.call : @parsers.unbuilt { parse.call }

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
