module Ctt::Schemas
  class UnionMembers
    ANY  = "any"
    NODE = "node"
    MARK = "mark"

    getter node_types = [] of String
    getter marks = [] of Attributes::DataType

    def initialize(@schema : Schema, @union : Syntax::UnionType, @attribute : String, @enums : EnumNames)
    end

    def read : Attributes::UnionType
      types = [] of Attributes::DataType
      members = [] of Attributes::UnionMember
      @union.members.each_with_index do |member, index|
        read = read(member, index)
        next members << Attributes::NodeMember.new(@node_types.last) unless read

        type = type(read, types)
        types << type
        members << Attributes::ValueMember.new(type, member.is_a?(Syntax::MarkType))
      end
      refuse_enum_node

      Attributes::UnionType.new(members)
    end

    private def read(member : Syntax::UnionMember, index : Int32) : {Attributes::DataType, Syntax::UnionMember}?
      refuse_alone(member, index)
      case member
      when Syntax::EnumType
        {@enums.read(member), member}
      when Syntax::MarkType
        marked(member)
      when Syntax::NamedType
        refuse_unbuilt if node?(member)
        node_type = @schema.node_type_or_value(member.name, member.position, member.exact)
        return held(node_type, member) if node_type

        {Attributes::DataType.named(member.name).not_nil!, member}
      else
        refuse_unbuilt
      end
    end

    private def type(
      read : {Attributes::DataType, Syntax::UnionMember},
      types : Array(Attributes::DataType),
    ) : Attributes::DataType
      type, member = read
      if type.is_a?(Attributes::EnumType)
        raise UnionEnumTwiceError.new(member.position, @attribute, written(member)) if types.any?(Attributes::EnumType)
      elsif types.includes?(type)
        raise UnionTwiceError.new(member.position, @attribute, type.name)
      end

      type
    end

    private def written(member : Syntax::UnionMember) : String
      names = member.is_a?(Syntax::MarkType) ? member.names : member.as?(Syntax::EnumType)

      names.try(&.written) || Syntax::EnumType::WRITTEN
    end

    private def marked(member : Syntax::MarkType) : {Attributes::DataType, Syntax::UnionMember}
      type = member.names.try { |names| @enums.read(names) } || Attributes::DataType.named(member.held).not_nil!
      @marks << type

      {type, member}
    end

    private def held(node_type : NodeType, member : Syntax::NamedType) : Nil
      raise UnionTwiceError.new(member.position, @attribute, node_type.keyword) if @node_types.includes?(node_type.name)

      @node_types << node_type.name

      nil
    end

    private def refuse_enum_node : Nil
      @union.members.each do |member|
        next unless member.is_a?(Syntax::EnumType)

        member.names.each do |name|
          next unless @node_types.any? { |node_type| node_type.naming.kebab == name.name }

          raise UnionEnumNodeError.new(name.position, @attribute, name.name)
        end
      end
    end

    private def refuse_alone(member : Syntax::UnionMember, index : Int32) : Nil
      case member
      when Syntax::LiteralType, Syntax::DefaultsType
        literal = literal(member).default
        raise UnionLiteralError.new(member.position, @attribute, literal.to_json, beside(index), literal.as_s?)
      when Syntax::RefType
        raise UnionAloneError.new(member.position, @attribute, shown(member), beside(index))
      when Syntax::NamedType
        raise UnionAloneError.new(member.position, @attribute, ANY, beside(index)) if any?(member)
      when Syntax::MarkType
        refuse_mark_literal(member, index)
      end
    end

    private def refuse_mark_literal(member : Syntax::MarkType, index : Int32) : Nil
      return unless member.defaults || member.default && member.offset != member.position

      raise UnionMarkLiteralError.new(member.position, @attribute, shown_mark(member), beside(index), member.held)
    end

    private def shown_mark(member : Syntax::MarkType) : String
      literals = member.defaults.try(&.entries.map(&.value.default)) || [member.default]

      "mark(#{literals.map(&.to_json).join(", ")})"
    end

    private def refuse_unbuilt : NoReturn
      raise Diagnostics::NotSupportedError.new(@union.position, @union.text)
    end

    private def beside(index : Int32) : String
      others = @union.members.each_with_index.reject { |_, at| at == index }.map { |other, _| shown(other) }

      Ctt::Wording.listed(others.to_a)
    end

    private def shown(member : Syntax::UnionMember) : String
      case member
      when Syntax::LiteralType, Syntax::DefaultsType then literal(member).default.to_json
      when Syntax::RefType                           then member.relation ? "a relation" : "a ref"
      when Syntax::MarkType                          then "a mark"
      when Syntax::EnumType                          then Attributes::EnumType::NAME.naming.article
      else
        any?(member) ? ANY : Attributes::DataType.shown(member.name)
      end
    end

    private def literal(member : Syntax::LiteralType | Syntax::DefaultsType) : Syntax::LiteralType
      member.is_a?(Syntax::LiteralType) ? member : member.entries.first.value
    end

    private def any?(member : Syntax::NamedType) : Bool
      !member.exact && member.name == ANY
    end

    private def node?(member : Syntax::NamedType) : Bool
      !member.exact && member.name == NODE
    end
  end
end
