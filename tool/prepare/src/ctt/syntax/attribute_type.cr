module Ctt::Syntax
  struct NamedType
    def renamed(& : String -> String) : AttributeType
      copy_with(name: yield name)
    end
  end

  struct RefType
    def renamed(& : String -> String) : AttributeType
      copy_with(node_type: yield node_type)
    end
  end

  struct UnionType
    def renamed(& : String -> String) : AttributeType
      copy_with(members: members.map { |member| member.renamed { |name| yield name }.as(UnionMember) })
    end
  end

  {% for type in %w(LiteralType DefaultsType MarkType EnumType) %}
    struct {{type.id}}
      def renamed(& : String -> String) : AttributeType
        self
      end
    end
  {% end %}
end
