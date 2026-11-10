module Bake::Parsing
  # A schema block, `<schema-block>`: attributes (`note: string?;`) and
  # kinds (`type { ... }`), a kind's block holding its own.
  class SchemaBlockParser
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
          next kinds << parse_kind(name) if cursor.current.kind.left_brace?

          attributes << parse_attribute(name)
        end
      end

      Syntax::SchemaBlock.new(attributes, kinds)
    end

    # `<kind>`: `type { ... }`, a name and its block.
    private def parse_kind(name : Token) : Syntax::SchemaKind
      Syntax::SchemaKind.new(name.text, name.position, parse)
    end

    # `<attribute>`: `note: string?;`, optional or not; lists aren't built yet.
    private def parse_attribute(name : Token) : Syntax::SchemaAttribute
      cursor.expect_assignment
      type = parse_type
      optional = cursor.accept?(TokenKind::Question)
      raise Diagnostics::NotSupportedError.new(cursor.current.position, "#{type}*") if cursor.current.kind.star?

      cursor.end_statement

      Syntax::SchemaAttribute.new(name.text, name.position, type, optional)
    end

    # `<type>`: a primitive; literals, unions, `json`, marks and kinds aren't
    # built yet.
    private def parse_type : String
      type = cursor.current
      raise Diagnostics::NotSupportedError.new(type.position, type.text) unless type.kind.name? && PRIMITIVES.includes?(type.text)

      cursor.advance.text
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
