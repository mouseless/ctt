module Bake::Parsing
  # A schema block, `<schema-block>`: attributes (`note: string?;`) and
  # kinds (`type { ... }`), a kind's block holding its own.
  class SchemaBlockParser
    # As JSON Schema names its types.
    PRIMITIVES = ["string", "number", "integer", "boolean"]
    # The type words not built yet; any other name is a primitive or a kind.
    UNBUILT_TYPES = ["json", "true", "false", "mark", "any", "ref", "rel"]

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
      raise Diagnostics::NotSupportedError.new(cursor.current.position, "#{type.text}*") if cursor.current.kind.star?

      cursor.end_statement

      Syntax::SchemaAttribute.new(name.text, name.position, type.text, type.position, optional)
    end

    # `<type>`: a name, a primitive or a kind, which loading tells apart;
    # literals, unions, `json`, marks and cross-links aren't built yet.
    private def parse_type : Token
      type = cursor.current
      raise Diagnostics::NotSupportedError.new(type.position, type.text) unless type.kind.name? && !UNBUILT_TYPES.includes?(type.text)

      cursor.advance
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
