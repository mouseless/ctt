module Bake::Parsing
  # A schema block, `<schema-block>`: attributes (`note: string?;`) and
  # node types (`class { ... }`), a node type's block holding its own.
  class SchemaBlockParser
    # As JSON Schema names its types.
    PRIMITIVES = ["string", "number", "integer", "boolean"]
    # The type words not built yet; any other name is a primitive or a node type.
    UNBUILT_TYPES = ["json", "any", "rel"]
    # `any` as a name, for any key of a key-value object, isn't built yet.
    ANY      = "any"
    BOOLEANS = {"true" => true, "false" => false}
    MARK     = "mark"
    REF      = "ref"
    # `mark` alone is `mark(true)`.
    MARK_TYPE    = "boolean"
    MARK_DEFAULT = JSON::Any.new(true)

    # The type words reading a type of their own, each by its parser.
    @typed : Hash(String, Proc(Syntax::AttributeType))

    def initialize(@parsers : ParserRegistry)
      @typed = {
        MARK => -> { parse_mark.as(Syntax::AttributeType) },
        REF  => -> { parse_ref.as(Syntax::AttributeType) },
      }
    end

    # The block from its `{`.
    def parse : Syntax::SchemaBlock
      open = cursor.expect(TokenKind::LeftBrace, "{")
      attributes = [] of Syntax::SchemaAttribute
      node_types = [] of Syntax::SchemaNodeType
      cursor.until_closed(open) do
        @parsers.recovering do
          name = cursor.expect_name
          next node_types << parse_node_type(name) if cursor.current.kind.left_brace?

          raise Diagnostics::NotSupportedError.new(name.position, name.text) if name.text == ANY

          attributes << parse_attribute(name)
        end
      end

      Syntax::SchemaBlock.new(attributes, node_types)
    end

    # `<node-type>`: `class { ... }`, a name and its block.
    private def parse_node_type(name : Token) : Syntax::SchemaNodeType
      Syntax::SchemaNodeType.new(name.text, name.position, parse)
    end

    # `<attribute>`: `note: string?;`, optional or not, or a list,
    # `properties: property*`.
    private def parse_attribute(name : Token) : Syntax::SchemaAttribute
      cursor.expect_assignment
      type = parse_attribute_type
      refuse_union
      optional = cursor.accept?(TokenKind::Question)
      list = !optional && cursor.accept?(TokenKind::Star)
      cursor.end_statement

      Syntax::SchemaAttribute.new(name.text, name.position, type, optional, list)
    end

    # A literal alone, a type word's own type, or a name.
    private def parse_attribute_type : Syntax::AttributeType
      current = cursor.current
      return parse_literal if literal?(current)

      if current.kind.name?
        @typed[current.text]?.try { |parse| return parse.call }
      end

      name = parse_type

      Syntax::NamedType.new(name.text, name.position)
    end

    # A literal alone, `visible: true`: a default, its type the literal's.
    private def parse_literal : Syntax::LiteralType
      literal = cursor.advance
      primitive, value = default(literal)

      Syntax::LiteralType.new(primitive, value, literal.position)
    end

    # `<mark>`: `mark`, `mark(string)`, or `mark(false)` with its default;
    # `mark` alone is `mark(true)`.
    private def parse_mark : Syntax::MarkType
      mark = cursor.advance
      return Syntax::MarkType.new(MARK_TYPE, MARK_DEFAULT, mark.position) unless attached?(TokenKind::LeftParen)

      cursor.advance
      type = literal?(cursor.current) ? parse_literal : parse_type
      cursor.expect(TokenKind::RightParen, ")")
      return Syntax::MarkType.new(type.primitive, type.default, type.position) if type.is_a?(Syntax::LiteralType)

      Syntax::MarkType.new(type.text, nil, type.position)
    end

    # `<ref>`: `ref(property)`, the node type it points at.
    private def parse_ref : Syntax::RefType
      cursor.advance
      cursor.expect(TokenKind::LeftParen, "(")
      node_type = cursor.expect_name
      cursor.expect(TokenKind::RightParen, ")")

      Syntax::RefType.new(node_type.text, node_type.position)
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

    private def attached?(kind : TokenKind) : Bool
      cursor.current.kind == kind && !cursor.current.spaced
    end

    # A name, a primitive or a node type, which loading tells apart; unions,
    # `json` and relations aren't built yet.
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
