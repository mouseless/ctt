module Bake::Parsing
  class LayerParser
    TIER     = "tier"
    LEVEL    = "level"
    AT       = "at"
    BEFORE   = "before"
    AFTER    = "after"
    ENDS     = {"first", "last"}
    RESERVED = {"min", "max", "absolutemin", "absolutemax", "global", "default"}

    def initialize(@parsers : ParserRegistry)
    end

    def parse : Array(Syntax::LayerEntry)
      cursor.advance
      cursor.advance
      open = cursor.expect(TokenKind::LeftBrace, "{")
      entries = [] of Syntax::LayerEntry
      cursor.until_closed(open) do
        axis = cursor.expect_name
        cursor.fail(axis, "expected '#{TIER}' or '#{LEVEL}', found '#{axis.text}'") unless {TIER, LEVEL}.includes?(axis.text)

        axis_open = cursor.expect(TokenKind::LeftBrace, "{")
        cursor.until_closed(axis_open) { entries << parse_entry(axis.text) }
      end

      entries
    end

    private def parse_entry(axis : String) : Syntax::LayerEntry
      name = cursor.expect_name
      cursor.fail(name, "'#{name.text}' is reserved for positions") if RESERVED.includes?(name.text)

      unless cursor.current.kind.left_brace?
        cursor.end_statement

        return Syntax::LayerEntry.new(axis, name.text, name.position, nil, nil, nil)
      end

      open = cursor.advance
      placement = nil.as(String?)
      target = nil.as(Token?)
      cursor.until_closed(open) do
        property = cursor.expect_name
        cursor.expect_assignment
        value = cursor.expect_name
        case property.text
        when AT
          cursor.fail(value, "expected first or last, found '#{value.text}'") unless ENDS.includes?(value.text)

          placement = value.text
        when BEFORE, AFTER
          placement = property.text
          target = value
        else
          cursor.fail(property, "unknown placement '#{property.text}'; use #{AT}, #{BEFORE} or #{AFTER}")
        end

        cursor.end_statement
      end

      Syntax::LayerEntry.new(axis, name.text, name.position, placement, target.try(&.text), target.try(&.position))
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
