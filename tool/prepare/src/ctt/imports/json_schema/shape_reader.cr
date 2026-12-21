module Ctt::Imports::JsonSchema
  class ShapeReader
    ENUM = KEY_ENUM

    getter? optional = false

    def initialize(@at : Position, @attribute : String, @errors : Array(Error), @names : Set(String))
    end

    def self.arrayed?(property : JSON::Any) : Bool
      members = property[KEY_ANY_OF]?.try(&.as_a?) || return false

      members.any? { |member| member[KEY_TYPE]?.try(&.as_s?) == Schemas::Schema::TYPE_LIST }
    end

    def plus_items(property : JSON::Any) : JSON::Any?
      members = property[KEY_ANY_OF].as_a
      before = members[0...-1]
      wanted = before.size == 1 ? before.first : JSON::Any.new({KEY_ANY_OF => JSON::Any.new(before)})
      items = members.last[KEY_ITEMS]?
      return items if items == wanted && !before.empty?

      refuse(Schemas::PlusShapeError.new(@at, @attribute))
    end

    def read(shape : JSON::Any, collected : Bool) : Syntax::AttributeType?
      if value = shape[KEY_CONST]?
        return refuse(Schemas::ConstError.new(@at, @attribute, value.to_json))
      end
      return refuse(Schemas::PropertyOneOfError.new(@at, @attribute)) if shape[KEY_ONE_OF]?
      return marked(shape, collected) if JsonSchema.mark_def?(shape)

      ref = shape[KEY_REF]?.try(&.as_s?)
      return referred(shape, ref) if ref
      return enumerated(shape) if shape[ENUM]?

      shape[KEY_ANY_OF]?.try(&.as_a?).try { |members| return any_of(members) }
      typed(shape)
    end

    private def typed(shape : JSON::Any) : Syntax::AttributeType?
      return named(Schemas::Schema::TYPE_JSON) if JsonSchema.json?(shape)

      types = JsonSchema.types(shape[KEY_TYPE]?) || return nil
      @optional = types.includes?(Schemas::Schema::TYPE_NULL)
      types -= [Schemas::Schema::TYPE_NULL]
      return named(types.first? || "") if types.size < 2

      union(types.map { |type| (named(type) || return nil).as(Syntax::UnionMember) }, types.join(" | "))
    end

    private def any_of(members : Array(JSON::Any)) : Syntax::AttributeType?
      return refuse_ref(members) if members.any? { |member| unbuilt?(member) }

      members = spread(members)

      written = [] of Syntax::UnionMember
      members.each do |member|
        next @optional = true if null?(member)
        return refuse(Schemas::NestedAnyOfError.new(@at, @attribute)) if member[KEY_ANY_OF]?

        written << (member(member) || return nil)
      end
      return written.first if written.size == 1

      union(written, members.compact_map { |member| shown(member) }.join(" | "))
    end

    private def spread(members : Array(JSON::Any)) : Array(JSON::Any)
      members.flat_map do |member|
        listed = member[KEY_TYPE]?.try(&.as_a?)
        next [member] if listed.nil? || JsonSchema.json?(member)

        listed.map { |type| JSON::Any.new({KEY_TYPE => type}) }
      end
    end

    private def union(written : Array(Syntax::UnionMember), text : String) : Syntax::UnionType
      Syntax::UnionType.new(written, text, @at)
    end

    private def member(member : JSON::Any) : Syntax::UnionMember?
      return marked(member, false) if JsonSchema.mark_def?(member)

      ref = member[KEY_REF]?.try(&.as_s?)
      if ref.in?(REF_DEF, REL_DEF)
        return Syntax::RefType.new("", @at, @at, relation: ref == REL_DEF)
      end
      return referred(member, ref) if ref
      return enumerated(member) if member[ENUM]?
      return named(Schemas::Schema::TYPE_JSON) if JsonSchema.json?(member)

      named(member[KEY_TYPE]?.try(&.as_s?) || "")
    end

    private def referred(shape : JSON::Any, ref : String) : Syntax::NamedType | Syntax::RefType | Nil
      case ref
      when REF_DEF, REL_DEF then return pointing(shape, ref == REL_DEF)
      when ANY_DEF          then return Syntax::NamedType.new(Schemas::UnionMembers::ANY, @at)
      when NODE_DEF         then return Syntax::NamedType.new(Schemas::UnionMembers::NODE, @at)
      end

      return refuse(Schemas::ExternalRefError.new(@at, @attribute, ref)) unless ref.starts_with?(REF_LOCAL)

      name = ref.lchop(REF_LOCAL).gsub("/#{KEY_DEFS}/", Schemas::Schema::NAME_NESTED)
      unless @names.includes?(name)
        return refuse(Schemas::UnknownRefNodeTypeError.new(@at, name.naming.kebab, @names.map(&.naming.kebab)))
      end

      Syntax::NamedType.new(name.naming.kebab, @at, exact: true)
    end

    private def pointing(shape : JSON::Any, relation : Bool) : Syntax::RefType?
      node_type = shape[REF_NODE_TYPE]?.try(&.as_s?).try(&.naming.kebab) || Schemas::UnionMembers::NODE
      return Syntax::RefType.new(node_type, @at, @at) unless relation

      opposite = shape[REL_OPPOSITE]?.try(&.as_a?) || [] of JSON::Any
      Syntax::RefType.new(
        node_type, @at, @at, true,
        role: named_word(shape[REL_ROLE]?),
        opposite: named_word(opposite[0]?),
        opposite_role: named_word(opposite[1]?),
      )
    end

    private def named_word(json : JSON::Any?) : Syntax::NamedType?
      json.try(&.as_s?).try { |word| Syntax::NamedType.new(word.naming.kebab, @at) }
    end

    private def marked(shape : JSON::Any, collected : Bool) : Syntax::MarkType?
      shape[REF_NODE_TYPE]?.try { |type| return mark_any(shape, type) }
      return mark_typed(shape) if shape[KEY_TYPE]?
      if names = shape[ENUM]?.try { enumerated(shape) }
        return Syntax::MarkType.new(Schemas::Schema::TYPE_ENUM, nil, @at, @at, names: names)
      end
      if literal = shape[KEY_DEFAULT]?
        held = collected ? nil : literal.to_value

        return Syntax::MarkType.new(literal_type(literal), held, @at, @at.copy_with(column: 1))
      end

      default = Parsing::SchemaBlockParser::MARK_DEFAULT unless collected
      Syntax::MarkType.new(Schemas::Schema::MARK_TYPE, default, @at, @at)
    end

    private def mark_any(shape : JSON::Any, type : JSON::Any) : Syntax::MarkType?
      any = ANY_DEF.lchop(REF_LOCAL)
      written = type.as_s? || type.to_json
      return refuse(Schemas::MarkNodeTypeError.new(@at, @attribute, written, any)) unless written == any
      return refuse(Schemas::MarkTypedBothError.new(@at, @attribute, any)) if shape[KEY_TYPE]?

      Syntax::MarkType.new(Schemas::Schema::TYPE_ANY, nil, @at, @at)
    end

    private def mark_typed(shape : JSON::Any) : Syntax::MarkType?
      return Syntax::MarkType.new(Schemas::Schema::TYPE_JSON, nil, @at, @at) if JsonSchema.json?(shape)

      types = JsonSchema.types(shape[KEY_TYPE]?) || [] of String
      primitive = Schemas::Schema::TYPE_PRIMITIVES + [Schemas::Schema::TYPE_NULL]
      wrong = types.find { |found| !primitive.includes?(found) }
      return refuse(Schemas::MarkOfNodeError.new(@at, @attribute, wrong)) if wrong

      @optional = types.includes?(Schemas::Schema::TYPE_NULL)
      held = (types - [Schemas::Schema::TYPE_NULL]).first? || Schemas::Schema::MARK_TYPE
      Syntax::MarkType.new(held, nil, @at, @at)
    end

    private def literal_type(literal : JSON::Any) : String
      case literal.raw
      when Bool       then Schemas::Schema::TYPE_BOOLEAN
      when Int, Float then Schemas::Schema::TYPE_NUMBER
      else                 Schemas::Schema::TYPE_STRING
      end
    end

    private def enumerated(shape : JSON::Any) : Syntax::EnumType?
      @optional = true if JsonSchema.types(shape[KEY_TYPE]?).try(&.includes?(Schemas::Schema::TYPE_NULL))
      names = (shape[ENUM].as_a? || [] of JSON::Any).map do |name|
        text = name.as_s? || return refuse(Schemas::EnumNotNameError.new(@at, @attribute, name.to_json))

        Syntax::NamedType.new(text, @at, exact: true)
      end

      Syntax::EnumType.new(names, @at, ENUM)
    end

    private def named(type : String) : Syntax::NamedType?
      if type == Schemas::Schema::TYPE_LIST || type == Schemas::Schema::TYPE_HASH
        return refuse(Schemas::TypeListShapeError.new(@at, @attribute, type))
      end
      return nil unless Attributes::DataType.named(type)

      Syntax::NamedType.new(type, @at)
    end

    private def unbuilt?(member : JSON::Any) : Bool
      ref = member[KEY_REF]?.try(&.as_s?) || return false
      return false if ref.in?(REF_DEF, REL_DEF, ANY_DEF, MARK_DEF, NODE_DEF)

      ref.lchop(REF_LOCAL).starts_with?('$')
    end

    private def null?(member : JSON::Any) : Bool
      member[KEY_TYPE]?.try(&.as_s?) == Schemas::Schema::TYPE_NULL
    end

    private def refuse_ref(members : Array(JSON::Any)) : Nil
      shown = members.compact_map { |member| shown(member) }

      refuse(Schemas::UnbuiltTypeError.new(@at, "#{@attribute}: #{shown.join(" | ")}"))
    end

    private def shown(member : JSON::Any) : String?
      return nil if null?(member)

      member[KEY_REF]?.try(&.as_s?).try { |ref| return shown_ref(ref) }
      return Schemas::Schema::TYPE_JSON if JsonSchema.json?(member)
      return ENUM if member[ENUM]?

      member[KEY_TYPE]?.try(&.as_s?)
    end

    private def shown_ref(ref : String) : String
      return Schemas::UnionMembers::NODE if ref == NODE_DEF
      return Schemas::UnionMembers::MARK if ref == MARK_DEF

      ref.lchop(REF_LOCAL).naming.kebab
    end

    private def refuse(error : Error) : Nil
      @errors << error

      nil
    end
  end
end
