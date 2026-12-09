module Ctt::Schemas
  class FileUnion
    ENUM = Schema::KEY_ENUM

    getter? optional = false
    getter node_types = [] of String
    getter marks = [] of Attributes::DataType

    def initialize(
      @file : String, @attribute : String, @errors : Array(Error),
      @names : Set(String) = Set(String).new,
      @families : Set(String) = Set(String).new,
    )
    end

    def read(shape : JSON::Any) : Attributes::DataType?
      shape[Schema::KEY_CONST]?.try { |value| return refuse(ConstError.new(@file, @attribute, value.to_json)) }
      return enumerated(shape) if shape[ENUM]?

      shape[Schema::KEY_ANY_OF]?.try(&.as_a?).try { |members| return any_of(members) }
      typed(shape)
    end

    private def enumerated(shape : JSON::Any) : Attributes::EnumType?
      names = Set(String).new
      (shape[ENUM].as_a? || [] of JSON::Any).each do |name|
        text = name.as_s? || return refuse(EnumNotNameError.new(@file, @attribute, name.to_json))
        return refuse(EnumNameTwiceError.new(@file, @attribute, text)) unless names.add?(text)
      end

      Attributes::EnumType.new(names.to_a)
    end

    private def typed(shape : JSON::Any) : Attributes::DataType?
      return nil if JsonShape.json?(shape)

      listed = shape[Schema::KEY_TYPE]?.try(&.as_a?) || return nil
      types = listed.compact_map(&.as_s?)
      @optional = types.includes?(Schema::TYPE_NULL)
      types -= [Schema::TYPE_NULL]
      return nil if types.size < 2

      union(types.map { |type| named(type) || return nil })
    end

    private def any_of(members : Array(JSON::Any)) : Attributes::DataType?
      return refuse_ref(members) if members.any? { |member| unbuilt?(member) }

      types = [] of Attributes::DataType
      members.each_with_index do |member, index|
        next @optional = true if null?(member)
        return refuse(NestedAnyOfError.new(@file, @attribute)) if member[Schema::KEY_ANY_OF]?

        mark = JsonShape.mark_def?(member)
        if !mark && (ref = member[Schema::KEY_REF]?.try(&.as_s?))
          held(ref, index, members) || return nil
          next
        end

        type = (mark ? marked(member, index, members) : member_type(member)) || return nil
        return refuse(UnionEnumTwiceError.new(@file, @attribute, ENUM)) if second_enum?(type, types)

        types << type
      end

      return nil if types.empty? && @node_types.size == 1

      types.size == 1 && @node_types.empty? ? types.first : union(types)
    end

    private def unbuilt?(member : JSON::Any) : Bool
      ref = member[Schema::KEY_REF]?.try(&.as_s?) || return false
      return false if [Schema::REF_DEF, Schema::REL_DEF, Schema::ANY_DEF, Schema::MARK_DEF].includes?(ref)

      name = ref.lchop(Schema::REF_LOCAL)
      name.starts_with?('$') || @families.includes?(name)
    end

    private def marked(member : JSON::Any, index : Int32, members : Array(JSON::Any)) : Attributes::DataType?
      if literal = member[Schema::KEY_DEFAULT]?
        type = Attributes::DataType.of(literal.to_value).try(&.name) || Schema::TYPE_STRING
        mark = "mark(#{literal.to_json})"

        return refuse(UnionMarkLiteralError.new(@file, @attribute, mark, beside(index, members), type))
      end
      typed = member[Schema::KEY_TYPE]? || member[ENUM]?
      type = typed ? member_type(member) : Attributes::BooleanType.new
      @marks << type if type

      type
    end

    private def held(ref : String, index : Int32, members : Array(JSON::Any)) : Bool?
      alone(ref).try { |type| return refuse(UnionAloneError.new(@file, @attribute, type, beside(index, members))) }

      name = ref.lchop(Schema::REF_LOCAL)
      unless @names.includes?(name)
        return refuse(UnknownRefNodeTypeError.new(@file, name.naming.kebab, @names.map(&.naming.kebab)))
      end
      return refuse(UnionTwiceError.new(@file, @attribute, name.naming.kebab)) if @node_types.includes?(name)

      @node_types << name

      true
    end

    private def alone(ref : String) : String?
      case ref
      when Schema::REF_DEF then "a ref"
      when Schema::REL_DEF then "a relation"
      when Schema::ANY_DEF then UnionMembers::ANY
      end
    end

    private def beside(index : Int32, members : Array(JSON::Any)) : String
      others = members.each_with_index.reject { |member, at| at == index || null?(member) }
      shown = others.map { |member, _| shown_beside(member) }

      Ctt::Wording.listed(shown.to_a)
    end

    private def shown_beside(member : JSON::Any) : String
      ref = member[Schema::KEY_REF]?.try(&.as_s?)
      return alone(ref) || shown_ref(ref).naming.article if ref
      return Attributes::EnumType::NAME.naming.article if member[ENUM]?

      Attributes::DataType.shown(shown(member) || "")
    end

    private def null?(member : JSON::Any) : Bool
      member[Schema::KEY_TYPE]?.try(&.as_s?) == Schema::TYPE_NULL
    end

    private def member_type(member : JSON::Any) : Attributes::DataType?
      return Attributes::JsonType.new if JsonShape.json?(member)
      return enumerated(member) if member[ENUM]?

      named(member[Schema::KEY_TYPE]?.try(&.as_s?) || "")
    end

    private def named(type : String) : Attributes::DataType?
      if type == Schema::TYPE_LIST || type == Schema::TYPE_HASH
        return refuse(TypeListShapeError.new(@file, @attribute, type))
      end

      Attributes::DataType.named(type)
    end

    private def union(types : Array(Attributes::DataType)) : Attributes::UnionType?
      types.each_with_index do |type, index|
        return refuse(UnionTwiceError.new(@file, @attribute, type.name)) if types.index(type) != index
      end

      Attributes::UnionType.new(types, @node_types, @marks)
    end

    private def second_enum?(type : Attributes::DataType, types : Array(Attributes::DataType)) : Bool
      type.is_a?(Attributes::EnumType) && types.any?(Attributes::EnumType)
    end

    private def refuse_ref(members : Array(JSON::Any)) : Nil
      shown = members.compact_map { |member| shown(member) }

      refuse(UnbuiltTypeError.new(@file, "#{@attribute}: #{shown.join(" | ")}"))
    end

    private def shown(member : JSON::Any) : String?
      return nil if member[Schema::KEY_TYPE]?.try(&.as_s?) == Schema::TYPE_NULL

      member[Schema::KEY_REF]?.try(&.as_s?).try { |ref| return shown_ref(ref) }
      return Schema::TYPE_JSON if JsonShape.json?(member)
      return ENUM if member[ENUM]?

      member[Schema::KEY_TYPE]?.try(&.as_s?)
    end

    private def shown_ref(ref : String) : String
      return UnionMembers::NODE if ref == Schema::NODE_DEF
      return UnionMembers::MARK if ref == Schema::MARK_DEF

      ref.lchop(Schema::REF_LOCAL).naming.kebab
    end

    private def refuse(error : Error) : Nil
      @errors << error

      nil
    end
  end
end
