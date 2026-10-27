module Bake
  class SheetParser
    DEFINE  = "define"
    TARGETS = {"annotations", "relations", "slots", "components"}

    def initialize(@parsers : ParserRegistry)
    end

    def parse : Sheet
      definitions = [] of AnnotationDefinition
      targets = [] of Target
      until cursor.at_end?
        if cursor.word?(DEFINE)
          definitions.concat(@parsers.defines.parse)
        elsif target_start?
          targets << parse_target
        else
          cursor.fail(cursor.current, "expected '#{DEFINE}' or a target (#{TARGETS.join(", ")}), found #{cursor.describe(cursor.current)}")
        end
      end

      Sheet.new(definitions, targets)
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
