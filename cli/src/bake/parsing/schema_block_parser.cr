module Bake::Parsing
  # A schema block, `<schema-block>`: attributes (`note: string?;`) and
  # kinds (`type { ... }`), a kind's block holding its own.
  class SchemaBlockParser
    # As JSON Schema names its types.
    PRIMITIVES = ["string", "number", "integer", "boolean"]
    # The type words not built yet; any other name is a primitive or a kind.
    UNBUILT_TYPES = ["json", "any", "ref", "rel"]
    # `any` as a name, for any key of a key-value object, isn't built yet.
    ANY      = "any"
    BOOLEANS = {"true" => true, "false" => false}
    MARK     = "mark"
    # `mark` alone is `mark(true)`.
    MARK_TYPE    = "boolean"
    MARK_DEFAULT = JSON::Any.new(true)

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

          raise Diagnostics::NotSupportedError.new(name.position, name.text) if name.text == ANY

          attributes << parse_attribute(name)
        end
      end

      Syntax::SchemaBlock.new(attributes, kinds)
    end

    # `<kind>`: `type { ... }`, a name and its block.
    private def parse_kind(name : Token) : Syntax::SchemaKind
      Syntax::SchemaKind.new(name.text, name.position, parse)
    end

    # `<attribute>`: `note: string?;`, optional or not, or a list,
    # `properties: property*`.
    private def parse_attribute(name : Token) : Syntax::SchemaAttribute
      cursor.expect_assignment
      return parse_default(name) if literal?(cursor.current)
      return parse_mark(name) if cursor.current.kind.name? && cursor.current.text == MARK

      type = parse_type
      refuse_union
      optional = cursor.accept?(TokenKind::Question)
      list = !optional && cursor.accept?(TokenKind::Star)
      cursor.end_statement

      Syntax::SchemaAttribute.new(name.text, name.position, type.text, type.position, optional, list: list)
    end

    # A literal alone, `visible: true;`, optional or not: a default, its
    # type the literal's.
    private def parse_default(name : Token) : Syntax::SchemaAttribute
      literal = cursor.advance
      refuse_union
      optional = cursor.accept?(TokenKind::Question)
      cursor.end_statement
      type, value = default(literal)

      Syntax::SchemaAttribute.new(name.text, name.position, type, literal.position, optional, value)
    end

    # `<mark>`: `mark`, `mark(string)`, or `mark(false)` with its default;
    # `mark` alone is `mark(true)`. A list, `mark(string)*`, takes a type.
    private def parse_mark(name : Token) : Syntax::SchemaAttribute
      mark = cursor.advance
      type, position, default = MARK_TYPE, mark.position, MARK_DEFAULT.as(JSON::Any?)
      if cursor.current.kind.left_paren? && !cursor.current.spaced
        cursor.advance
        if literal?(cursor.current)
          literal = cursor.advance
          position = literal.position
          type, default = default(literal)
        else
          inner = parse_type
          type, position, default = inner.text, inner.position, nil
        end

        cursor.expect(TokenKind::RightParen, ")")
      end

      optional = cursor.accept?(TokenKind::Question)
      list = !optional && cursor.accept?(TokenKind::Star)
      cursor.end_statement

      Syntax::SchemaAttribute.new(name.text, name.position, type, position, optional, default, mark: true, list: list)
    end

    # `string | number` or `"low" | "high"`: unions and enums aren't built
    # yet.
    private def refuse_union : Nil
      current = cursor.current
      raise Diagnostics::NotSupportedError.new(current.position, current.text) if current.kind.pipe?
    end

    # The type a literal gives, and its value as JSON.
    private def default(literal : Token) : {String, JSON::Any}
      return {"string", JSON::Any.new(literal.text)} if literal.kind.text?
      return {"boolean", JSON::Any.new(BOOLEANS[literal.text])} if literal.kind.name?

      {"number", JSON.parse(literal.text)}
    end

    private def literal?(token : Token) : Bool
      token.kind.text? || token.kind.number? || (token.kind.name? && BOOLEANS.has_key?(token.text))
    end

    # `<type>`: a name, a primitive or a kind, which loading tells apart;
    # literals, unions, `json`, marks and cross-links aren't built yet.
    private def parse_type : Token
      type = cursor.current
      unless type.kind.name? && !UNBUILT_TYPES.includes?(type.text)
        raise Diagnostics::NotSupportedError.new(type.position, type.text)
      end

      cursor.advance
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
