module Ctt::Schemas
  class DeclareRelations
    ROLE     = "role"
    WAY_BACK = "way back"

    def initialize(@schema : Schemas::Schema, @errors : Array(Error))
    end

    def execute : Nil
      relations = @schema.node_types_and_root.flat_map do |owner|
        owner.attributes.each_value.select(&.relation).map { |attribute| {keyword(owner), attribute} }.to_a
      end

      relations.each { |owner, attribute| declare(owner, attribute) }
    end

    private def declare(owner : String?, attribute : Attributes::Attribute) : Nil
      attribute.node_types.each { |far| declare(owner, attribute, @schema.node_types[far].keyword) }
    end

    private def declare(owner : String?, attribute : Attributes::Attribute, far : String) : Nil
      relation = attribute.relation.not_nil!
      name = attribute.key.naming.kebab
      relation.role.try do |role|
        next @errors << SelfRoleError.new(relation.at, role, far) if far == owner && role.naming.same?(name)

        declare(far, role, role_attribute(role, relation.at), ROLE, owner)
      end

      relation.opposite.try { |opposite| declare_way_back(owner, far, opposite, relation.way_back(name)) }
    end

    private def declare_way_back(
      owner : String?, far : String, opposite : String,
      back : Attributes::Relation,
    ) : Nil
      declare(far, opposite, way_back(owner, back), WAY_BACK, owner)
      back.role.try { |role| declare(owner, role, role_attribute(role, back.at), ROLE, far) }
    end

    private def declare(
      keyword : String?, name : String, expected : Attributes::Attribute,
      giver : String, owner : String?,
    ) : Nil
      Diagnostics::Collecting.collect(@errors) do
        key = @schema.attribute_key(keyword, name, false)
        existing = (keyword ? @schema.node_type(keyword) : @schema.root).try(&.attribute(key))
        next @schema.declare(keyword, expected.copy_with(key: key)) unless existing
        next if same?(existing, expected)

        raise FarEndTypeError.new(
          existing.declared || expected.declared.not_nil!,
          name,
          existing.shown_held,
          keyword || Schema::ROOT_NAME,
          giver,
          owner || Schema::ROOT_NAME,
        )
      end
    end

    private def role_attribute(role : String, at : Position | String) : Attributes::Attribute
      if node_type = @schema.node_type(role)
        return Attributes::Attribute.new(
          role,
          attribute_type: Attributes::AttributeType::NodeType,
          node_types: [node_type.name],
          optional: true,
          declared: at,
        )
      end

      Attributes::Attribute.new(
        role,
        attribute_type: Attributes::AttributeType::Mark,
        data_type: Attributes::BooleanType.new,
        optional: true,
        default: Trees::Value.new(true),
        declared: at,
      )
    end

    private def way_back(owner : String?, relation : Attributes::Relation) : Attributes::Attribute
      pointed = owner ? @schema.node_type(owner).not_nil! : @schema.root

      Attributes::Attribute.new(
        relation.opposite.not_nil!,
        attribute_type: Attributes::AttributeType::Ref,
        node_types: [pointed.name],
        data_type: Attributes::StringType.new,
        optional: true,
        relation: relation,
        declared: relation.at,
        pointing: Attributes::NodeMember.new(pointed.name, pointed.keyword),
      )
    end

    private def same?(declared : Attributes::Attribute, expected : Attributes::Attribute) : Bool
      declared.attribute_type == expected.attribute_type &&
        declared.collection == expected.collection &&
        declared.node_types == expected.node_types &&
        declared.data_type.try(&.name) == expected.data_type.try(&.name) &&
        declared.relation == expected.relation
    end

    private def keyword(node_type : NodeType) : String?
      node_type.keyword unless node_type.name == Schema::ROOT_NAME
    end
  end
end
