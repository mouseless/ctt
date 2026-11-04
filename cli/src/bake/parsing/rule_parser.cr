module Bake::Parsing
  class RuleParser
    def initialize(@parsers : ParserRegistry)
    end

    # The rule, then the `&::name { ... }` rules nested in it.
    def parse : Array(Syntax::Rule)
      first = cursor.current
      selectors = [@parsers.selectors.parse]
      while cursor.accept?(TokenKind::Comma)
        selectors << @parsers.selectors.parse
      end

      order, default = @parsers.orders.parse
      @parsers.keeping { raise DefaultPlacementError.new(first.position) if default }

      declarations, nested = parse_body(selectors, order)

      [Syntax::Rule.new(selectors, declarations, first.position, first.comment, order)] + nested
    end

    # A rule's `{ ... }`: its declarations, and the rules nested in it.
    private def parse_body(selectors : Array(Syntax::Selector), order : Syntax::OrderSpec?) : {Array(Syntax::Declaration), Array(Syntax::Rule)}
      open = cursor.expect(TokenKind::LeftBrace, "{")
      declarations = [] of Syntax::Declaration
      nested = [] of Syntax::Rule
      cursor.until_closed(open) do
        @parsers.recovering do
          next if cursor.accept?(TokenKind::Semicolon)
          next nested.concat(parse_part(selectors, order)) if part_start?

          declarations << @parsers.declarations.parse
        end
      end

      {declarations, nested}
    end

    # `&::name { ... }`: the parent's selectors, ending at that pseudo-element.
    private def parse_part(selectors : Array(Syntax::Selector), outer : Syntax::OrderSpec?) : Array(Syntax::Rule)
      first = cursor.advance
      part = @parsers.selectors.parse_pseudo_element
      order, _ = @parsers.orders.parse
      ending = selectors.map(&.ending_at(part))
      declarations, nested = parse_body(ending, order)

      [Syntax::Rule.new(ending, declarations, first.position, first.comment, order, outer)] + nested
    end

    private def part_start? : Bool
      cursor.current.kind.ampersand? && cursor.peek.kind.double_colon? && !cursor.peek.spaced
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
