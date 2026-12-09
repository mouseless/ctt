module Ctt::Schemas
  class FileUnion
    ENUM = Schema::KEY_ENUM

    getter? optional = false

    def initialize(@file : String, @attribute : String, @errors : Array(Error))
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
      return refuse_ref(members) if members.any?(&.[Schema::KEY_REF]?)

      types = [] of Attributes::DataType
      members.each do |member|
        next @optional = true if member[Schema::KEY_TYPE]?.try(&.as_s?) == Schema::TYPE_NULL
        return refuse(NestedAnyOfError.new(@file, @attribute)) if member[Schema::KEY_ANY_OF]?

        type = member_type(member) || return nil
        return refuse(UnionEnumTwiceError.new(@file, @attribute, ENUM)) if second_enum?(type, types)

        types << type
      end

      types.size == 1 ? types.first : union(types)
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

      Attributes::UnionType.new(types)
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

      ref.lchop(Schema::REF_LOCAL).naming.kebab
    end

    private def refuse(error : Error) : Nil
      @errors << error

      nil
    end
  end
end
