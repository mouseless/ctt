module Ctt::Schemas
  class UnionMembers
    ANY  = "any"
    NODE = "node"

    def initialize(@schema : Schema, @union : Syntax::UnionType, @attribute : String, @enums : EnumNames)
    end

    def read : Array(Attributes::DataType)
      types = [] of Attributes::DataType
      @union.members.each_with_index { |member, index| types << read(member, index, types) }

      types
    end

    private def read(
      member : Syntax::UnionMember, index : Int32,
      types : Array(Attributes::DataType),
    ) : Attributes::DataType
      refuse_alone(member, index)
      case member
      when Syntax::EnumType
        raise UnionEnumTwiceError.new(member.position, @attribute) if types.any?(Attributes::EnumType)

        @enums.read(member)
      when Syntax::NamedType
        refuse_unbuilt if node?(member) || @schema.node_type_or_value(member.name, member.position, member.exact)

        data_type = Attributes::DataType.named(member.name).not_nil!
        raise UnionTwiceError.new(member.position, @attribute, member.name) if types.includes?(data_type)

        data_type
      else
        refuse_unbuilt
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
      end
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
