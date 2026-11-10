module Bake::Parsing
  # `@source schema`'s block: attributes (`note: string?;`) and kinds
  # (`type { ... }`), a kind's block holding its own.
  class SchemaParser
    # As JSON Schema names its types.
    PRIMITIVES = ["string", "number", "integer", "boolean"]

    def initialize(@parsers : ParserRegistry)
    end

    # The block from its `{`.
    def parse : Syntax::SchemaBlock
      open = cursor.expect(TokenKind::LeftBrace, "{")
      attributes = [] of Syntax::SchemaAttribute
      kinds = [] of Syntax::SchemaKind
      cursor.until_closed(open) do
        @parsers.recovering do
          name = cursor.expect_name
          next kinds << Syntax::SchemaKind.new(name.text, name.position, parse) if cursor.current.kind.left_brace?

          attributes << parse_attribute(name)
        end
      end

      Syntax::SchemaBlock.new(attributes, kinds)
    end

    # `note: string?;`: a primitive, optional or not; lists, defaults and
    # other types aren't built yet.
    private def parse_attribute(name : Token) : Syntax::SchemaAttribute
      cursor.expect_assignment
      type = cursor.current
      raise Diagnostics::NotSupportedError.new(type.position, type.text) unless type.kind.name? && PRIMITIVES.includes?(type.text)

      cursor.advance
      optional = cursor.accept?(TokenKind::Question)
      raise Diagnostics::NotSupportedError.new(cursor.current.position, "#{type.text}*") if cursor.current.kind.star?

      cursor.end_statement

      Syntax::SchemaAttribute.new(name.text, name.position, type.text, optional)
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
