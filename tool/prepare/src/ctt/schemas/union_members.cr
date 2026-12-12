module Ctt::Schemas
  class UnionMembers
    ANY  = Schemas::Schema::TYPE_ANY
    NODE = "node"
    MARK = "mark"

    def initialize(@schema : Schema, @union : Syntax::UnionType, @attribute : String, @enums : EnumNames)
    end

    def read : Attributes::UnionType
      members = [] of Attributes::UnionMember
      @union.members.each_with_index do |member, index|
        read = read(member, index)
        refuse_covered(members, read, index)
        members << read
      end
      union = Attributes::UnionType.new(members)
      refuse_enum_node(union.node_types)

      union
    end

    private def read(member : Syntax::UnionMember, index : Int32) : Attributes::UnionMember
      refuse_alone(member, index)
      case member
      when Syntax::EnumType
        Attributes::ValueMember.new(@enums.read(member))
      when Syntax::MarkType
        Attributes::MarkMember.new(member.names.try { |names| @enums.read(names) } || named(member.held))
      when Syntax::NamedType
        return @schema.every_node_member if node?(member)
        return Attributes::AnyMember.new if any?(member)
        return @schema.family_member(member.name) if @schema.family?(member.name)

        node_type = @schema.node_type_or_value(member.name, member.position, member.exact)
        return @schema.node_member(node_type) if node_type

        Attributes::ValueMember.new(named(member.name))
      else
        refuse_unbuilt
      end
    end

    private def named(name : String) : Attributes::DataType
      Attributes::DataType.named(name).not_nil!
    end

    private def refuse_covered(
      members : Array(Attributes::UnionMember),
      read : Attributes::UnionMember,
      index : Int32,
    ) : Nil
      member = @union.members[index]
      members.each_with_index do |held, at|
        coverer, covered, covered_at = held.covers?(read) ? {held, read, index} : {read, held, at}
        next unless coverer.covers?(covered)

        beside = shown(@union.members[covered_at])
        raise coverer.covering_error(covered, member.position, @attribute, written(member), beside)
      end
    end

    private def written(member : Syntax::UnionMember) : String
      names = member.is_a?(Syntax::MarkType) ? member.names : member.as?(Syntax::EnumType)

      names.try(&.written) || Syntax::EnumType::WRITTEN
    end

    private def refuse_enum_node(node_types : Array(String)) : Nil
      @union.members.each do |member|
        next unless member.is_a?(Syntax::EnumType)

        member.names.each do |name|
          next unless node_types.any? { |node_type| node_type.naming.kebab == name.name }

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
