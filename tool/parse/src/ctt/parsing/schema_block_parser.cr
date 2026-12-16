require "./registered_parser"

module Ctt::Parsing
  class SchemaBlockParser
    include RegisteredParser

    WORD_ANY      = Schemas::Schema::TYPE_ANY
    WORD_MARK     = "mark"
    WORD_REF      = "ref"
    WORD_REL      = "rel"
    WORD_OPPOSITE = "opposite"
    WORD_FAMILY   = "family"

    TYPE_CALLS = {WORD_MARK, WORD_REF, WORD_REL, WORD_OPPOSITE}

    SHAPES = {
      TokenKind::Star => Attributes::ArrayShape.new,
      TokenKind::Plus => Attributes::PlusShape.new,
      TokenKind::Hash => Attributes::HashShape.new,
    }

    MARK_DEFAULT = Trees::Value.new(true)
    EMPTY_BLOCK  = Syntax::SchemaBlock.new([] of Syntax::SchemaAttribute, [] of Syntax::SchemaNodeType)

    enum Within
      Schema
      NodeType
      Family
    end

    @type_word_parsers : Hash(String, Proc(Syntax::AttributeType))

    def initialize(@parsers : ParserRegistry)
      @type_word_parsers = {
        WORD_MARK                  => -> { parse_mark.as(Syntax::AttributeType) },
        WORD_REF                   => -> { parse_ref.as(Syntax::AttributeType) },
        WORD_REL                   => -> { parse_rel.as(Syntax::AttributeType) },
        Schemas::Schema::TYPE_ENUM => -> { parse_enum.as(Syntax::AttributeType) },
      }
    end

    def parse(within : Within = Within::NodeType) : Syntax::SchemaBlock
      open = cursor.expect(TokenKind::LeftBrace)
      attributes = [] of Syntax::SchemaAttribute
      node_types = [] of Syntax::SchemaNodeType
      recovery.statements(open) do
        name = @parsers.token.name
        refuse_root(name)
        next node_types << parse_family(name, within) if family?
        next node_types << parse_node_type(name) if cursor.current.kind.left_brace?
        next node_types << bare_node_type(name) if cursor.accept?(TokenKind::Semicolon)

        raise SemicolonBeforeBraceError.new(cursor.current.position) if cursor.current.kind.right_brace?
        raise FamilyAttributeError.new(name.position) if within.family?

        attributes << parse_attribute(@parsers.token.attribute_name(name))
      end

      Syntax::SchemaBlock.new(attributes, node_types)
    end

    private def parse_node_type(name : Token) : Syntax::SchemaNodeType
      Syntax::SchemaNodeType.new(name.text, name.position, parse, name.exact)
    end

    private def family? : Bool
      current = cursor.current

      current.kind.name? && current.text == WORD_FAMILY
    end

    private def parse_family(name : Token, within : Within) : Syntax::SchemaNodeType
      raise FamilyInFamilyError.new(name.position, name.text) if within.family?
      raise FamilyInNodeTypeError.new(name.position) if within.node_type?

      cursor.advance
      block = cursor.accept?(TokenKind::Semicolon) ? EMPTY_BLOCK : parse(Within::Family)

      Syntax::SchemaNodeType.new(name.text, name.position, block, name.exact, family: true)
    end

    private def refuse_root(name : Token) : Nil
      return if name.exact || name.text != Schemas::Schema::ROOT_NAME
      return unless cursor.current.kind.left_brace? || cursor.current.kind.semicolon?

      raise RootBlockError.new(name.position)
    end

    private def bare_node_type(name : Token) : Syntax::SchemaNodeType
      Syntax::SchemaNodeType.new(name.text, name.position, EMPTY_BLOCK, name.exact, bare: true)
    end

    private def parse_attribute(name : Token) : Syntax::SchemaAttribute
      cursor.expect_assignment
      type = parse_attribute_type
      defaults = defaults(type)
      optional = !defaults && cursor.accept?(TokenKind::Question)
      marker = cursor.advance if !optional && SHAPES.has_key?(cursor.current.kind)
      shape = marker.try { |token| SHAPES[token.kind] } || defaults.try { |given| implied_shape(given) }
      cursor.end_statement
      at = marker.try(&.position) || defaults.try(&.position)

      Syntax::SchemaAttribute.new(name.text, name.position, type, optional, shape, at, name.exact)
    end

    private def implied_shape(defaults : Syntax::DefaultsType) : Attributes::CollectionShape
      defaults.keyed? ? Attributes::HashShape.new : Attributes::ArrayShape.new
    end

    private def parse_attribute_type : Syntax::AttributeType
      start = cursor.index
      first = parse_member
      return first unless cursor.current.kind.pipe?

      members = [first] of Syntax::UnionMember
      while cursor.accept?(TokenKind::Pipe)
        members << parse_member
      end

      Syntax::UnionType.new(members, cursor.text_since(start), first.position)
    end

    private def parse_member : Syntax::UnionMember
      current = cursor.current
      return parse_defaults if literal?(current)

      @type_word_parsers[current.keyword]?.try { |parse| return parse.call.as(Syntax::UnionMember) }

      name = parse_type

      Syntax::NamedType.new(name.text, name.position, name.exact)
    end

    private def defaults(type : Syntax::AttributeType) : Syntax::DefaultsType?
      return type if type.is_a?(Syntax::DefaultsType)

      type.defaults if type.is_a?(Syntax::MarkType)
    end

    private def parse_defaults : Syntax::LiteralType | Syntax::DefaultsType
      first = parse_entry
      return first.value if first.key.nil? && !cursor.current.kind.comma?

      entries = [first]
      while cursor.accept?(TokenKind::Comma)
        entries << parse_entry
      end

      Syntax::DefaultsType.new(entries, (first.key || first.value).position)
    end

    private def parse_entry : Syntax::DefaultEntry
      value = parse_literal
      return Syntax::DefaultEntry.new(nil, value) unless value.default.as_s? && literal?(cursor.current)

      Syntax::DefaultEntry.new(value, parse_literal)
    end

    private def parse_literal : Syntax::LiteralType
      literal = @parsers.token.number_in_range(cursor.advance)
      primitive, value = default(literal)

      Syntax::LiteralType.new(primitive, value, literal.position)
    end

    private def parse_mark : Syntax::MarkType
      mark = cursor.advance
      cursor.refuse_spaced_paren(mark.text)
      unless cursor.attached?(TokenKind::LeftParen)
        return Syntax::MarkType.new(Schemas::Schema::MARK_TYPE, MARK_DEFAULT, mark.position, mark.position)
      end

      type = cursor.parenthesized(mark.text) { literal?(cursor.current) ? parse_defaults : parse_held }
      if type.is_a?(Syntax::EnumType)
        return Syntax::MarkType.new(Schemas::Schema::TYPE_ENUM, nil, mark.position, type.position, names: type)
      end
      if type.is_a?(Syntax::LiteralType)
        return Syntax::MarkType.new(type.primitive, type.default, mark.position, type.position)
      end
      if type.is_a?(Syntax::DefaultsType)
        return Syntax::MarkType.new(type.primitive, nil, mark.position, type.position, type)
      end

      Syntax::MarkType.new(type.text, nil, mark.position, type.position)
    end

    private def parse_enum : Syntax::EnumType
      word = cursor.advance
      names = cursor.parenthesized(word.text) { cursor.separated { @parsers.token.name } }
      named = names.map { |name| Syntax::NamedType.new(name.text, name.position, name.exact) }

      Syntax::EnumType.new(named, word.position)
    end

    private def parse_ref : Syntax::RefType
      ref = cursor.advance
      node_type = cursor.parenthesized(ref.text) { far_type }

      Syntax::RefType.new(node_type.text, ref.position, node_type.position, exact: node_type.exact)
    end

    private def parse_rel : Syntax::RefType
      rel = cursor.advance
      node_type, role = cursor.parenthesized(rel.text) { {far_type, parse_role} }
      opposite, opposite_role = parse_opposite

      Syntax::RefType.new(
        node_type.text, rel.position, node_type.position, true, role, opposite, opposite_role, node_type.exact,
      )
    end

    private def far_type : Token
      node_type = @parsers.token.name
      if node_type.keyword == WORD_ANY
        raise ExpectedError.new(node_type.position, "a node type or node", cursor.describe(node_type))
      end

      node_type
    end

    private def parse_opposite : {Syntax::NamedType?, Syntax::NamedType?}
      return {nil, nil} unless cursor.current.keyword == WORD_OPPOSITE

      opposite = cursor.advance

      cursor.parenthesized(opposite.text) { {named(@parsers.token.name), parse_role} }
    end

    private def parse_role : Syntax::NamedType?
      named(@parsers.token.name) if cursor.accept?(TokenKind::Comma)
    end

    private def named(name : Token) : Syntax::NamedType
      name = @parsers.token.attribute_name(name)

      Syntax::NamedType.new(name.text, name.position, name.exact)
    end

    private def default(literal : Token) : {String, Trees::Value}
      return {Schemas::Schema::TYPE_STRING, Trees::Value.new(literal.text)} if literal.kind.text?
      if literal.kind.name?
        return {Schemas::Schema::TYPE_BOOLEAN, Trees::Value.new(Syntax::Value::BOOLEANS[literal.text])}
      end

      {Schemas::Schema::TYPE_NUMBER, Syntax::Value.number(literal.text)}
    end

    private def literal?(token : Token) : Bool
      token.kind.text? || token.kind.number? || Syntax::Value::BOOLEANS.has_key?(token.keyword)
    end

    private def parse_held : Token | Syntax::EnumType
      type = cursor.current
      return parse_enum if type.kind.name? && type.keyword == Schemas::Schema::TYPE_ENUM
      return cursor.advance if type.kind.name? && Schemas::Schema::TYPE_VALUES.includes?(type.keyword)

      raise ExpectedError.new(type.position, "a primitive, json, an enum or a literal", cursor.describe(type))
    end

    private def parse_type : Token
      type = cursor.current
      raise ExpectedError.new(type.position, "a type", cursor.describe(type)) unless type.kind.name?

      cursor.advance
    end
  end
end
