require "./registered_parser"

module Ctt::Parsing
  # A schema block, `<schema-block>`: attributes (`note: string?;`) and
  # node types (`class { ... }`, or `paginator;` for an empty one), a node
  # type's block holding its own.
  class SchemaBlockParser
    include RegisteredParser

    # As JSON Schema names its types.
    PRIMITIVES = [Domain::Schema::STRING_TYPE, Domain::Schema::NUMBER_TYPE, Domain::Schema::INTEGER_TYPE,
                  Domain::Schema::BOOLEAN_TYPE]
    UNBUILT_TYPES = ["json", "node", "any", "rel"]
    MARK          = "mark"
    REF           = "ref"
    FAMILY        = "family"
    # `mark` alone is `mark(true)`.
    MARK_DEFAULT = JSON::Any.new(true)

    @type_word_parsers : Hash(String, Proc(Syntax::AttributeType))

    def initialize(@parsers : ParserRegistry)
      @type_word_parsers = {
        MARK => -> { parse_mark.as(Syntax::AttributeType) },
        REF  => -> { parse_ref.as(Syntax::AttributeType) },
      }
    end

    def parse : Syntax::SchemaBlock
      open = cursor.expect(TokenKind::LeftBrace)
      attributes = [] of Syntax::SchemaAttribute
      node_types = [] of Syntax::SchemaNodeType
      recovery.statements(open) do
        name = @parsers.token.name
        refuse_family(name)
        next node_types << parse_node_type(name) if cursor.current.kind.left_brace?
        next node_types << bare_node_type(name) if cursor.accept?(TokenKind::Semicolon)

        raise SemicolonBeforeBraceError.new(cursor.current.position) if cursor.current.kind.right_brace?

        attributes << parse_attribute(name)
      end

      Syntax::SchemaBlock.new(attributes, node_types)
    end

    # `<node-type>`: `class { ... }`
    private def parse_node_type(name : Token) : Syntax::SchemaNodeType
      Syntax::SchemaNodeType.new(name.text, name.position, parse, name.exact)
    end

    # A `<family>`, `panel family { ... }`, comes later.
    private def refuse_family(name : Token) : Nil
      current = cursor.current
      return unless current.kind.name? && current.text == FAMILY

      raise Diagnostics::NotSupportedError.new(name.position, "#{name.text} #{FAMILY}")
    end

    # A bare `<node-type>`, `paginator;`: as `paginator { }`.
    private def bare_node_type(name : Token) : Syntax::SchemaNodeType
      empty = Syntax::SchemaBlock.new([] of Syntax::SchemaAttribute, [] of Syntax::SchemaNodeType)

      Syntax::SchemaNodeType.new(name.text, name.position, empty, name.exact, bare: true)
    end

    # `<attribute>`: `note: string?;`, optional or not, or a collection,
    # `properties: property*` or `texts: string#`.
    private def parse_attribute(name : Token) : Syntax::SchemaAttribute
      cursor.expect_assignment
      type = parse_attribute_type
      refuse_union
      optional = cursor.accept?(TokenKind::Question)
      list = !optional && cursor.accept?(TokenKind::Star)
      hash = cursor.advance.position if !optional && !list && cursor.current.kind.hash?
      cursor.end_statement

      Syntax::SchemaAttribute.new(name.text, name.position, type, optional, list, hash, name.exact)
    end

    private def parse_attribute_type : Syntax::AttributeType
      current = cursor.current
      return parse_literal if literal?(current)

      if current.kind.name?
        @type_word_parsers[current.text]?.try { |parse| return parse.call }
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

    # `<mark>`: `mark`, `mark(string)`, or `mark(false)` with its default.
    private def parse_mark : Syntax::MarkType
      mark = cursor.advance
      cursor.refuse_spaced_paren(mark.text)
      unless cursor.attached?(TokenKind::LeftParen)
        return Syntax::MarkType.new(Domain::Schema::MARK_TYPE, MARK_DEFAULT, mark.position)
      end

      type = cursor.parenthesized(mark.text) { literal?(cursor.current) ? parse_literal : parse_type }
      return Syntax::MarkType.new(type.primitive, type.default, type.position) if type.is_a?(Syntax::LiteralType)

      Syntax::MarkType.new(type.text, nil, type.position)
    end

    # `<ref>`: `ref(property)`
    private def parse_ref : Syntax::RefType
      ref = cursor.advance
      node_type = cursor.parenthesized(ref.text) { @parsers.token.name }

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
      return {Domain::Schema::STRING_TYPE, JSON::Any.new(literal.text)} if literal.kind.text?
      return {Domain::Schema::BOOLEAN_TYPE, JSON::Any.new(Syntax::Value::BOOLEANS[literal.text])} if literal.kind.name?

      {Domain::Schema::NUMBER_TYPE, JSON.parse(literal.text)}
    end

    private def literal?(token : Token) : Bool
      token.kind.text? || token.kind.number? || (token.kind.name? && Syntax::Value::BOOLEANS.has_key?(token.text))
    end

    # A primitive or a node type, which loading tells apart.
    private def parse_type : Token
      type = cursor.current
      unless type.kind.name? && !UNBUILT_TYPES.includes?(type.text)
        raise Diagnostics::NotSupportedError.new(type.position, type.text)
      end

      cursor.advance
    end
  end
end
